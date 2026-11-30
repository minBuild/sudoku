import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 세계 지도 그림 (`assets/world/art/*.png`).
///
/// Google Gemini 로 만든 3×3 스프라이트 시트를 `test/tool/slice_sprites_test.dart` 로
/// 칸별 투명 PNG 로 자른 것이다 (2026-11-30). 한 번 디코딩해 앱 전체가 같이 쓴다.
class MapArt {
  MapArt._(this._images);

  final Map<String, ui.Image> _images;

  ui.Image? operator [](String name) => _images[name];

  static List<String> get sprites => [
    'crown',
    'pin',
    'flag',
    'compass',
    'cloud1',
    'cloud2',
    ...landmarks.values,
  ];

  /// 랜드마크 스프라이트 (= [landmarks] 의 값).
  static List<String> get landmarkSprites => landmarks.values.toList();

  /// 도시 ID → 랜드마크 스프라이트. 지도에서 서로 겹치면 앞선 것이 보인다.
  static const landmarks = {
    // 1차 (2026-11-30)
    'paris-fr': 'lm_eiffel',
    'new-york-us': 'lm_liberty',
    'london-gb': 'lm_bigben',
    'cairo-eg': 'lm_pyramids',
    'rome-it': 'lm_colosseum',
    'tokyo-jp': 'lm_fuji',
    'agra-in': 'lm_tajmahal',
    'seoul-kr': 'lm_sungnyemun',
    'beijing-cn': 'lm_templeofheaven',
    // 유럽
    'moscow-ru': 'lm_stbasil',
    'athens-gr': 'lm_parthenon',
    'istanbul-tr': 'lm_hagiasophia',
    'berlin-de': 'lm_brandenburg',
    'amsterdam-nl': 'lm_windmill',
    'lisbon-pt': 'lm_belem',
    'prague-cz': 'lm_charlesbridge',
    'madrid-es': 'lm_alcala',
    // 아시아·오세아니아
    'bangkok-th': 'lm_watarun',
    // 교토는 오사카와 너무 가까워 지도에는 오사카 성만 보인다 (도시 시트에는 도리이).
    'osaka-jp': 'lm_osakacastle',
    'kyoto-jp': 'lm_torii',
    'hong-kong-hk': 'lm_junk',
    'shanghai-cn': 'lm_pavilion',
    'mumbai-in': 'lm_gatewayindia',
    'kathmandu-np': 'lm_stupa',
    'sydney-au': 'lm_kangaroo',
    // 아메리카·아프리카
    'washington-d-c-us': 'lm_capitol',
    'mexico-city-mx': 'lm_teotihuacan',
    'rio-de-janeiro-br': 'lm_sugarloaf',
    'havana-cu': 'lm_classiccar',
    'san-francisco-us': 'lm_cablecar',
    'los-angeles-us': 'lm_palms',
    'cape-town-za': 'lm_tablemountain',
    'nairobi-ke': 'lm_giraffe',
  };

  static String asset(String sprite) => 'assets/world/art/$sprite.png';

  /// 다 읽으면 채워진다. 실패하면 null 로 남고 지도는 그림 없이 그린다.
  static final ValueNotifier<MapArt?> loaded = ValueNotifier(null);
  static Future<MapArt?>? _loading;

  /// 한 번만 읽는다. throw 하지 않는다.
  static Future<MapArt?> ensure({AssetBundle? bundle}) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<MapArt?> _load(AssetBundle bundle) async {
    try {
      final images = <String, ui.Image>{};
      for (final s in sprites) {
        final data = await bundle.load(asset(s));
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        images[s] = (await codec.getNextFrame()).image;
      }
      return loaded.value = MapArt._(images);
    } catch (e) {
      debugPrint('MapArt: 지도 그림을 읽지 못함 ($e)');
      _loading = null;
      return null;
    }
  }

  /// 테스트용: 이미 디코딩한 그림을 넣는다.
  @visibleForTesting
  static void debugSet(Map<String, ui.Image>? images) {
    loaded.value = images == null ? null : MapArt._(images);
    _loading = images == null ? null : Future.value(loaded.value);
  }
}
