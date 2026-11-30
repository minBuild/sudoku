import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 나라. 이름은 앱 언어 → 없으면 영어.
@immutable
class Country {
  const Country({required this.code, required this.names, this.iso2});

  /// Natural Earth `ADM0_A3` (예: `KOR`).
  final String code;

  /// ISO 3166-1 alpha-2. 없는 지역도 있다.
  final String? iso2;
  final Map<String, String> names;

  String name(String lang) => names[lang] ?? names['en'] ?? code;

  /// 국기 이모지. ISO 코드가 없으면 빈 문자열.
  String get flag {
    final c = iso2;
    if (c == null) return '';
    return String.fromCharCodes([
      for (final u in c.codeUnits) 0x1F1E6 + u - 0x41,
    ]);
  }
}

/// 도전할 수 있는 도시 1개.
@immutable
class City {
  const City({
    required this.id,
    required this.country,
    required this.x,
    required this.y,
    required this.rank,
    required this.capital,
    required this.names,
  });

  /// 서버 문서 ID 에 들어가는 고정 ID (예: `seoul-kr`). 바꾸면 기록과 끊긴다.
  final String id;

  /// [Country.code].
  final String country;

  /// 지도 폭·높이에 대한 비율 [0, 1]. y 는 아래쪽이 +.
  final double x, y;

  /// 0 이 가장 중요하다 (라벨 우선순위).
  final int rank;
  final bool capital;
  final Map<String, String> names;

  String name(String lang) => names[lang] ?? names['en']!;
}

/// 세계 지도·도시 데이터 (`assets/world/`, 생성: tool/gen_world.dart).
class WorldData {
  WorldData({
    required this.aspect,
    required this.cities,
    required this.countries,
    required this.rings,
    this.ringColors = const [],
  });

  /// 지도 폭 / 높이.
  final double aspect;

  /// 중요도 순.
  final List<City> cities;
  final Map<String, Country> countries;

  /// 나라 윤곽 고리. 각 고리는 `[x0, y0, x1, y1, …]` 비율 좌표.
  final List<Float32List> rings;

  /// 고리별 나라 색 번호 (0~5, 이웃 나라끼리 다름). 비어 있으면 한 색.
  final List<int> ringColors;

  late final Map<String, City> _byId = {for (final c in cities) c.id: c};

  City? city(String id) => _byId[id];

  Country? countryOf(City c) => countries[c.country];

  /// 도시 이름·나라 이름(앱 언어·영어)으로 찾는다. 대소문자와 라틴 악센트는 무시한다.
  List<City> search(String query, String lang) {
    final q = foldForSearch(query.trim());
    if (q.isEmpty) return const [];
    bool hit(Map<String, String> names) => [
      names[lang],
      names['en'],
    ].any((n) => n != null && foldForSearch(n).contains(q));
    final byCity = <City>[];
    final byCountry = <City>[];
    for (final c in cities) {
      if (hit(c.names)) {
        byCity.add(c);
      } else if (countries[c.country] case final k? when hit(k.names)) {
        byCountry.add(c);
      }
    }
    return [...byCity, ...byCountry];
  }

  /// `cities.json` + `map.bin` 해석. 형식이 다르면 [FormatException].
  static WorldData parse(String citiesJson, Uint8List mapBin) {
    final j = jsonDecode(citiesJson) as Map<String, dynamic>;
    if (j['v'] != 1) throw const FormatException('cities.json 버전');
    Map<String, String> names(Object? m) => {
      for (final e in (m as Map).entries) e.key as String: e.value as String,
    };
    final countries = {
      for (final e in (j['countries'] as Map<String, dynamic>).entries)
        e.key: Country(
          code: e.key,
          iso2: (e.value as Map)['cc'] as String?,
          names: names((e.value as Map)['n']),
        ),
    };
    final list = j['cities'] as List;
    final cities = [
      for (var i = 0; i < list.length; i++)
        if (list[i] case final Map<String, dynamic> c)
          City(
            id: c['id'] as String,
            country: c['c'] as String,
            x: (c['x'] as num).toDouble(),
            y: (c['y'] as num).toDouble(),
            rank: i,
            capital: c['cap'] == 1,
            names: names(c['n']),
          ),
    ];

    final b = ByteData.sublistView(mapBin);
    if (b.lengthInBytes < 14 || ascii.decode(mapBin.sublist(0, 4)) != 'WSM1') {
      throw const FormatException('map.bin 형식');
    }
    final w = b.getFloat32(4, Endian.little);
    final h = b.getFloat32(8, Endian.little);
    final nCountries = b.getUint16(12, Endian.little);
    final colors = {
      for (final e in ((j['colors'] as Map?) ?? const {}).entries)
        e.key as String: (e.value as num).toInt(),
    };
    var o = 14;
    final rings = <Float32List>[];
    final ringColors = <int>[];
    for (var k = 0; k < nCountries; k++) {
      final code = ascii.decode(mapBin.sublist(o, o + 3)).trim();
      o += 3;
      final nRings = b.getUint16(o, Endian.little);
      o += 2;
      for (var r = 0; r < nRings; r++) {
        final n = b.getUint16(o, Endian.little);
        o += 2;
        final ring = Float32List(n * 2);
        for (var i = 0; i < n * 2; i++) {
          ring[i] = b.getUint16(o, Endian.little) / 65535;
          o += 2;
        }
        rings.add(ring);
        ringColors.add(colors[code] ?? 0);
      }
    }
    return WorldData(
      aspect: w / h,
      cities: cities,
      countries: countries,
      rings: rings,
      ringColors: ringColors,
    );
  }
}

/// 앱 언어 이름(`AppLocalizations.localeName`) → 데이터 언어 키.
String worldLang(String localeName) {
  final parts = localeName.split(RegExp('[_-]'));
  if (parts.first == 'zh' && parts.contains('Hant')) return 'zh_Hant';
  return parts.first;
}

const _fold = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ā': 'a',
  'ă': 'a',
  'ą': 'a', //
  'ç': 'c', 'ć': 'c', 'č': 'c', 'ď': 'd', 'đ': 'd', //
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ē': 'e',
  'ė': 'e',
  'ę': 'e',
  'ě': 'e', //
  'ğ': 'g',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ī': 'i',
  'ı': 'i',
  'į': 'i', //
  'ł': 'l', 'ñ': 'n', 'ń': 'n', 'ň': 'n', //
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ō': 'o',
  'ő': 'o', //
  'ř': 'r',
  'ś': 's',
  'ş': 's',
  'š': 's',
  'ș': 's',
  'ß': 'ss',
  'ť': 't',
  'ț': 't', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ů': 'u', 'ű': 'u', //
  'ý': 'y', 'ÿ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z', //
};

final _skip = RegExp(r"[\s\-'’.,()]");

/// 검색용 정규화: 소문자, 라틴 악센트 제거, 공백·구두점 제거.
String foldForSearch(String s) {
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final f = _fold[ch] ?? ch;
    if (_skip.hasMatch(f)) continue;
    b.write(f);
  }
  return b.toString();
}

/// 에셋을 한 번만 읽어 [data] 에 둔다. 해석은 별도 isolate 에서 한다.
class WorldRepository {
  WorldRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// 테스트용: 이미 읽은 데이터.
  WorldRepository.fixed(WorldData d) : _bundle = rootBundle {
    data.value = d;
    _loading = Future.value(d);
  }

  static const citiesAsset = 'assets/world/cities.json';
  static const mapAsset = 'assets/world/map.bin';

  final AssetBundle _bundle;
  final ValueNotifier<WorldData?> data = ValueNotifier(null);
  Future<WorldData>? _loading;

  Future<WorldData> load() => _loading ??= _load().then(
    (d) => data.value = d,
    onError: (Object e) {
      _loading = null;
      throw e;
    },
  );

  Future<WorldData> _load() async {
    final json = await _bundle.loadString(citiesAsset, cache: false);
    final bin = await _bundle.load(mapAsset);
    return compute(_parse, (
      json,
      bin.buffer.asUint8List(bin.offsetInBytes, bin.lengthInBytes),
    ));
  }

  static WorldData _parse((String, Uint8List) a) => WorldData.parse(a.$1, a.$2);
}
