import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/services/world/map_art.dart';
import 'package:sudoku/services/world/world_data.dart';

WorldData loadWorld() => WorldData.parse(
  File('assets/world/cities.json').readAsStringSync(),
  File('assets/world/map.bin').readAsBytesSync(),
);

void main() {
  final w = loadWorld();

  test('도시 ID 는 고유하고 서버 문서 ID 에 쓸 수 있다', () {
    final ids = w.cities.map((c) => c.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final id in ids) {
      expect(RegExp(r'^[a-z0-9-]{2,40}$').hasMatch(id), isTrue, reason: id);
    }
  });

  test('모든 나라에 수도가 있고 좌표는 지도 안이다', () {
    expect(w.cities.length, greaterThan(400));
    expect(w.aspect, closeTo(2.2, 0.1));
    for (final c in w.cities) {
      expect(c.x, inInclusiveRange(0, 1), reason: c.id);
      expect(c.y, inInclusiveRange(0, 1), reason: c.id);
      expect(w.countryOf(c), isNotNull, reason: c.id);
      expect(c.names['en'], isNotEmpty, reason: c.id);
    }
    final capitals = w.cities.where((c) => c.capital).map((c) => c.country);
    expect(capitals.toSet().length, greaterThan(180));
    expect(w.rings.length, greaterThan(200));
  });

  test('주요 도시와 언어별 이름 (행정 접미사 없음)', () {
    final seoul = w.city('seoul-kr')!;
    expect(seoul.name('ko'), '서울');
    expect(seoul.name('ja'), 'ソウル');
    expect(seoul.name('en'), 'Seoul');
    expect(seoul.name('ca'), 'Seoul', reason: '없는 언어는 영어');
    expect(w.countryOf(seoul)!.flag, '🇰🇷');
    expect(w.city('tokyo-jp')!.name('ko'), '도쿄');
    expect(w.city('beijing-cn')!.name('zh'), '北京');
    expect(w.city('kuwait-city-kw')!.name('ko'), '쿠웨이트 시');
    for (final id in ['new-york-us', 'paris-fr', 'london-gb', 'sao-paulo-br']) {
      expect(w.city(id), isNotNull, reason: id);
    }
  });

  test('검색: 대소문자·악센트·띄어쓰기 무시, 도시 이름이 나라보다 먼저', () {
    expect(w.search('seoul', 'en').first.id, 'seoul-kr');
    expect(w.search('서울', 'ko').first.id, 'seoul-kr');
    expect(w.search('SAO PAULO', 'en').first.id, 'sao-paulo-br');
    final korea = w.search('korea', 'en').map((c) => c.id);
    expect(korea, containsAll(['seoul-kr', 'busan-kr', 'pyongyang-kp']));
    expect(w.search('   ', 'en'), isEmpty);
    expect(w.search('zzzzqq', 'en'), isEmpty);
  });

  test('worldLang: 번체 중국어만 따로', () {
    expect(worldLang('ko'), 'ko');
    expect(worldLang('zh'), 'zh');
    expect(worldLang('zh_Hant'), 'zh_Hant');
    expect(worldLang('pt_BR'), 'pt');
  });

  testWidgets('앱 에셋 번들(pubspec 등록)에서 읽는다', (tester) async {
    final repo = WorldRepository();
    final d = await tester.runAsync(repo.load);
    expect(d!.cities.length, w.cities.length);
    expect(repo.data.value, same(d));
  });

  testWidgets('지도 그림: 랜드마크 도시가 데이터에 있고 그림은 모두 번들에서 읽힌다', (tester) async {
    for (final id in MapArt.landmarks.keys) {
      expect(w.city(id), isNotNull, reason: id);
    }
    // 같은 그림을 두 도시에 쓰지 않는다.
    expect(MapArt.landmarks.values.toSet().length, MapArt.landmarks.length);
    // 폴더의 그림은 모두 쓰인다 (안 쓰는 그림이 앱 용량을 늘리지 않게).
    final files = {
      for (final f in Directory('assets/world/art').listSync())
        if (f.path.endsWith('.png'))
          f.uri.pathSegments.last.replaceAll('.png', ''),
    };
    expect(files, {...MapArt.sprites, ...MapArt.landmarks.values});
    addTearDown(() => MapArt.debugSet(null));
    final art = await tester.runAsync(MapArt.ensure);
    expect(art, isNotNull);
    for (final s in MapArt.sprites) {
      expect(art![s], isNotNull, reason: s);
    }
    // 랜드마크는 지도에 보일 때 읽는다: 처음엔 null, 읽고 나면 그림.
    expect(art!.landmark('lm_eiffel'), isNull);
    await tester.runAsync(() async {
      for (var i = 0; i < 300 && art.landmark('lm_eiffel') == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(art.landmark('lm_eiffel'), isNotNull);
    // 모든 랜드마크 그림이 번들에 있고 디코딩된다.
    await tester.runAsync(() async {
      for (final s in MapArt.landmarks.values) {
        final data = await rootBundle.load(MapArt.asset(s));
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final img = (await codec.getNextFrame()).image;
        expect(
          math.max(img.width, img.height),
          inInclusiveRange(96, 256),
          reason: s,
        );
        img.dispose();
      }
    });
  });

  test('형식이 틀리면 FormatException', () {
    expect(
      () => WorldData.parse(
        '{"v":2}',
        File('assets/world/map.bin').readAsBytesSync(),
      ),
      throwsFormatException,
    );
  });
}
