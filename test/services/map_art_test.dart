import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/services/world/map_art.dart';

/// 어떤 키든 같은 작은 PNG 를 주는 번들.
class _OnePngBundle extends CachingAssetBundle {
  _OnePngBundle(this.bytes);

  final Uint8List bytes;
  var loads = 0;

  /// 이 이름이 들어간 키는 없는 파일처럼 실패한다.
  String? missing;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    if (missing != null && key.contains(missing!)) {
      throw Exception('Unable to load asset: "$key".');
    }
    return ByteData.sublistView(bytes);
  }
}

void main() {
  testWidgets('랜드마크 캐시: 화면에 쓰는 것은 버리지 않고, 나머지는 최근 96개만 둔다', (tester) async {
    final bundle = _OnePngBundle(
      File('assets/world/art/flag.png').readAsBytesSync(),
    );
    addTearDown(() => MapArt.debugSet(null));
    final art = (await tester.runAsync(() => MapArt.ensure(bundle: bundle)))!;
    Future<void> waitUntil(bool Function() done) => tester.runAsync(() async {
      for (var i = 0; i < 300 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });

    // 한 화면에 120개: 처음엔 읽기만 시작한다.
    final names = [for (var i = 0; i < 120; i++) 'lm_x$i'];
    art.nextFrame();
    for (final n in names) {
      expect(art.landmark(n), isNull);
    }
    await waitUntil(() => art.debugLandmarkCount == 120);
    // 모두 화면에 있었으니 96개를 넘어도 버리지 않는다 (다시 읽지 않는다).
    final loads = bundle.loads;
    art.nextFrame();
    for (final n in names) {
      expect(art.landmark(n), isNotNull, reason: n);
    }
    expect(bundle.loads, loads);

    // 다음 화면에는 10개만: 새 그림을 읽고 나면 최근 96개로 줄어든다.
    art.nextFrame();
    for (final n in names.take(10)) {
      expect(art.landmark(n), isNotNull);
    }
    expect(art.landmark('lm_new'), isNull);
    await waitUntil(() => art.debugLandmarkCount == 96);
    expect(art.debugLandmarkCount, 96);
    art.nextFrame();
    for (final n in [...names.take(10), 'lm_new']) {
      expect(art.landmark(n), isNotNull, reason: n);
    }
    // 오래 안 쓴 것은 버려져 다시 읽는다.
    expect(art.landmark(names[10]), isNull);
  });

  testWidgets('읽지 못한 랜드마크는 다시 시도하지 않는다', (tester) async {
    final bundle = _OnePngBundle(
      File('assets/world/art/flag.png').readAsBytesSync(),
    )..missing = 'lm_missing';
    addTearDown(() => MapArt.debugSet(null));
    final art = (await tester.runAsync(() => MapArt.ensure(bundle: bundle)))!;
    final loads = bundle.loads;
    for (var i = 0; i < 3; i++) {
      art.nextFrame();
      expect(art.landmark('lm_missing'), isNull);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    expect(bundle.loads, loads + 1);
  });
}
