import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'landmarks.dart';

/// 세계 지도 그림 (`assets/world/art/*.png`).
///
/// Google Gemini 로 만든 스프라이트 시트를 `test/tool/slice_sprites_test.dart` 로 칸별 투명 PNG
/// (랜드마크는 192px·256색)로 자른 것이다 (2026-11-30). 공통 그림(왕관·핀·구름…)은 한 번에
/// 읽어 두고, 랜드마크는 수백 개라 지도에 보일 때 읽어 최근 [_keep] 개만 메모리에 둔다
/// (지금 화면에 그린 것은 그보다 많아도 버리지 않는다).
class MapArt {
  MapArt._(this._images, this._bundle);

  final Map<String, ui.Image> _images;
  final AssetBundle? _bundle;

  /// 읽은 랜드마크. 맵 순서 = 최근에 쓴 순서라 앞에서부터 버린다.
  final _landmarks = <String, ui.Image>{};
  final _pending = <String>{};
  final _failed = <String>{};
  final _lastFrame = <String, int>{};
  var _frame = 0;
  static const _keep = 96;

  /// 공통 그림.
  static const sprites = [
    'crown',
    'pin',
    'flag',
    'compass',
    'cloud1',
    'cloud2',
  ];

  /// 도시 ID → 랜드마크 스프라이트. 지도에서 서로 겹치면 앞선 것이 보인다.
  static const landmarks = kLandmarks;

  static String asset(String sprite) => 'assets/world/art/$sprite.png';

  /// 랜드마크를 하나 읽을 때마다 바뀐다 (지도가 다시 그린다).
  static final ValueNotifier<int> landmarkLoads = ValueNotifier(0);

  /// 공통 그림.
  ui.Image? operator [](String name) => _images[name];

  /// 지도가 그리기 시작할 때 부른다. 이번 그림에 쓴 랜드마크는 버리지 않는다.
  void nextFrame() => _frame++;

  /// 랜드마크 그림. 아직 안 읽었으면 읽기 시작하고 null 을 준다 (다 읽으면 [landmarkLoads]).
  ui.Image? landmark(String sprite) {
    if (_images[sprite] case final img?) return img;
    if (_landmarks.remove(sprite) case final img?) {
      _lastFrame[sprite] = _frame;
      return _landmarks[sprite] = img; // 최근에 쓴 것으로
    }
    final bundle = _bundle;
    if (bundle != null && !_failed.contains(sprite) && _pending.add(sprite)) {
      _loadLandmark(bundle, sprite);
    }
    return null;
  }

  Future<void> _loadLandmark(AssetBundle bundle, String sprite) async {
    try {
      _landmarks[sprite] = await _decode(bundle, sprite);
      _lastFrame[sprite] = _frame;
      while (_landmarks.length > _keep) {
        final oldest = _landmarks.keys.first;
        // 가장 오래된 것도 지난 그림에 쓰였다면 모두 화면에 있다: 버리지 않는다.
        if (_lastFrame[oldest] == _frame) break;
        _landmarks.remove(oldest)!.dispose();
        _lastFrame.remove(oldest);
      }
      landmarkLoads.value++;
    } catch (e) {
      _failed.add(sprite);
      debugPrint('MapArt: $sprite 를 읽지 못함 ($e)');
    } finally {
      _pending.remove(sprite);
    }
  }

  static Future<ui.Image> _decode(AssetBundle bundle, String sprite) async {
    final data = await bundle.load(asset(sprite));
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    return (await codec.getNextFrame()).image;
  }

  /// 공통 그림을 다 읽으면 채워진다. 실패하면 null 로 남고 지도는 그림 없이 그린다.
  static final ValueNotifier<MapArt?> loaded = ValueNotifier(null);
  static Future<MapArt?>? _loading;

  /// 공통 그림을 한 번만 읽는다. throw 하지 않는다.
  static Future<MapArt?> ensure({AssetBundle? bundle}) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<MapArt?> _load(AssetBundle bundle) async {
    try {
      final images = <String, ui.Image>{
        for (final s in sprites) s: await _decode(bundle, s),
      };
      return loaded.value = MapArt._(images, bundle);
    } catch (e) {
      debugPrint('MapArt: 지도 그림을 읽지 못함 ($e)');
      _loading = null;
      return null;
    }
  }

  /// 테스트용: 메모리에 있는 랜드마크 수.
  @visibleForTesting
  int get debugLandmarkCount => _landmarks.length;

  /// 테스트용: 이미 디코딩한 그림(공통·랜드마크)을 넣는다. 여기 없는 랜드마크는 읽지 않는다.
  @visibleForTesting
  static void debugSet(Map<String, ui.Image>? images) {
    loaded.value = images == null ? null : MapArt._(images, null);
    _loading = images == null ? null : Future.value(loaded.value);
  }
}
