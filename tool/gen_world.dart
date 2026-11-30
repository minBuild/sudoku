// 세계 지도·도시 데이터 생성기. Natural Earth(퍼블릭 도메인) GeoJSON 을 읽는다.
// 실행: dart run tool/gen_world.dart <GeoJSON 폴더>
//   폴더에 ne_110m_admin_0_countries.geojson, ne_50m_admin_0_countries.geojson,
//   ne_50m_populated_places.geojson, ne_110m_land.geojson 이 있어야 한다.
//   받는 곳: https://github.com/nvkelso/natural-earth-vector/tree/master/geojson
// 출력:
//   assets/world/map.bin                 나라 윤곽 (Equal Earth 투영, u16 양자화)
//   assets/world/cities.json             도시·나라 이름 (앱 언어 중 Natural Earth 에 있는 것)
//   lib/widgets/brand/globe_land.g.dart  아이콘 지구본(정사 투영)의 육지 윤곽
//
// 도시 ID(`seoul-kr`)는 서버 문서 ID 에 들어간다. 이미 쓰인 ID 가 바뀌면
// 그 도시의 이번 달 1등 기록과 이어지지 않으므로, 원본을 갱신할 때 ID 변화를 확인한다.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// 앱 언어 → Natural Earth `NAME_xx` 접미사. 여기에 없는 앱 언어는 영어 이름을 쓴다.
const _langs = {
  'ar': 'AR',
  'de': 'DE',
  'el': 'EL',
  'es': 'ES',
  'fr': 'FR',
  'he': 'HE',
  'hi': 'HI',
  'hu': 'HU',
  'id': 'ID',
  'it': 'IT',
  'ja': 'JA',
  'ko': 'KO',
  'nl': 'NL',
  'pl': 'PL',
  'pt': 'PT',
  'ru': 'RU',
  'sv': 'SV',
  'tr': 'TR',
  'uk': 'UK',
  'vi': 'VI',
  'zh': 'ZH',
  'zh_Hant': 'ZHT',
};

/// 인구 기준(수도는 인구와 무관하게 넣는다).
const _minPopulation = 1000000;

/// 나라 색 수. 이웃 나라끼리 다른 색이 되도록 탐욕 배정한다.
const _colorCount = 6;

/// 아이콘 지구본의 중심 (경도, 위도).
const _globeLon = 12.0;
const _globeLat = 22.0;

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('사용법: dart run tool/gen_world.dart <GeoJSON 폴더>');
    exit(64);
  }
  final dir = args.single;
  Map<String, dynamic> read(String name) =>
      jsonDecode(File('$dir/$name.geojson').readAsStringSync())
          as Map<String, dynamic>;

  final countries110 = read('ne_110m_admin_0_countries');
  final countries50 = read('ne_50m_admin_0_countries');
  final places = read('ne_50m_populated_places');
  final land = read('ne_110m_land');

  // ---------------- 지도 (Equal Earth) ----------------
  final shapes = <String, List<List<math.Point<double>>>>{};
  for (final f in _features(countries110)) {
    final p = f['properties'] as Map<String, dynamic>;
    final code = p['ADM0_A3'] as String;
    if (code == 'ATA') continue; // 남극: 고를 도시가 없다.
    for (final ring in _outerRings(f['geometry'] as Map<String, dynamic>)) {
      (shapes[code] ??= []).add([
        for (final c in ring) _equalEarth(c[0], c[1]),
      ]);
    }
  }

  // 도시 고르기: 수도(Admin-0*) + 인구 100만 이상. 과학기지·유적지는 뺀다.
  final selected = <Map<String, dynamic>>[];
  for (final f in _features(places)) {
    final p = f['properties'] as Map<String, dynamic>;
    final cls = p['FEATURECLA'] as String;
    if (cls == 'Scientific station' || cls == 'Historic place') continue;
    final pop = (p['POP_MAX'] as num).toInt();
    if (!cls.startsWith('Admin-0') && pop < _minPopulation) continue;
    selected.add(p);
  }
  // 중요도 순(라벨 우선순위): scalerank 오름차순 → 인구 내림차순.
  selected.sort((a, b) {
    final s = (a['SCALERANK'] as num).compareTo(b['SCALERANK'] as num);
    if (s != 0) return s;
    return (b['POP_MAX'] as num).compareTo(a['POP_MAX'] as num);
  });

  final cityPts = [
    for (final p in selected)
      _equalEarth(
        (p['LONGITUDE'] as num).toDouble(),
        (p['LATITUDE'] as num).toDouble(),
      ),
  ];

  // 경계 상자: 지도 + 도시, 위아래 2% 여백.
  var xMin = double.infinity, xMax = -double.infinity;
  var yMin = double.infinity, yMax = -double.infinity;
  void grow(math.Point<double> q) {
    xMin = math.min(xMin, q.x);
    xMax = math.max(xMax, q.x);
    yMin = math.min(yMin, q.y);
    yMax = math.max(yMax, q.y);
  }

  for (final rings in shapes.values) {
    for (final r in rings) {
      r.forEach(grow);
    }
  }
  cityPts.forEach(grow);
  final padY = (yMax - yMin) * 0.02;
  yMin -= padY;
  yMax += padY;
  final w = xMax - xMin, h = yMax - yMin;

  // 화면 좌표: x 오른쪽, y 아래쪽. [0,1] 비율.
  double fx(math.Point<double> q) => (q.x - xMin) / w;
  double fy(math.Point<double> q) => (yMax - q.y) / h;

  final bin = BytesBuilder();
  final head = ByteData(14)
    ..setUint8(0, 0x57) // W
    ..setUint8(1, 0x53) // S
    ..setUint8(2, 0x4D) // M
    ..setUint8(3, 0x31) // 1
    ..setFloat32(4, w, Endian.little)
    ..setFloat32(8, h, Endian.little)
    ..setUint16(12, shapes.length, Endian.little);
  bin.add(head.buffer.asUint8List());
  var points = 0;
  final codes = shapes.keys.toList()..sort();
  for (final code in codes) {
    final rings = shapes[code]!;
    bin.add(ascii.encode(code.padRight(3).substring(0, 3)));
    bin.add(_u16(rings.length));
    for (final r in rings) {
      bin.add(_u16(r.length));
      for (final q in r) {
        bin.add(_u16((fx(q) * 65535).round().clamp(0, 65535)));
        bin.add(_u16((fy(q) * 65535).round().clamp(0, 65535)));
      }
      points += r.length;
    }
  }
  final mapFile = File('assets/world/map.bin');
  await mapFile.parent.create(recursive: true);
  await mapFile.writeAsBytes(bin.takeBytes());

  // ---------------- 도시·나라 ----------------
  final countryProps = {
    for (final f in _features(countries50))
      (f['properties'] as Map<String, dynamic>)['ADM0_A3'] as String:
          f['properties'] as Map<String, dynamic>,
  };

  final usedIds = <String>{};
  final cities = <Map<String, dynamic>>[];
  final countries = <String, Map<String, dynamic>>{};
  for (var i = 0; i < selected.length; i++) {
    final p = selected[i];
    final code = p['ADM0_A3'] as String;
    final cp = countryProps[code];
    final iso =
        _iso2(cp?['ISO_A2_EH']) ?? _iso2(cp?['ISO_A2']) ?? _iso2(p['ISO_A2']);
    final id = _uniqueId(
      _slug(p['NAMEASCII'] as String? ?? p['NAME_EN'] as String),
      (iso ?? code).toLowerCase(),
      usedIds,
    );
    final en = (p['NAME_EN'] as String?)?.trim().isNotEmpty == true
        ? (p['NAME_EN'] as String).trim()
        : (p['NAME'] as String).trim();
    cities.add({
      'id': id,
      'c': code,
      'x': _round(fx(cityPts[i]), 5),
      'y': _round(fy(cityPts[i]), 5),
      if ((p['FEATURECLA'] as String).startsWith('Admin-0 capital')) 'cap': 1,
      'n': _cityNames(p, en),
    });
    countries.putIfAbsent(code, () {
      final enName =
          (cp?['NAME_EN'] as String?)?.trim() ??
          (p['ADM0NAME'] as String).trim();
      return {
        'cc': ?iso,
        'n': cp == null ? {'en': enName} : _names(cp, enName),
      };
    });
  }

  // 나라 색: 경계 점을 공유하면 이웃. 이웃 많은 나라부터 쓰지 않은 가장 작은 색.
  final owners = <int, Set<String>>{};
  for (final MapEntry(key: code, value: rings) in shapes.entries) {
    for (final r in rings) {
      for (final q in r) {
        final k = (fx(q) * 65535).round() * 65536 + (fy(q) * 65535).round();
        (owners[k] ??= {}).add(code);
      }
    }
  }
  final neighbors = {for (final c in shapes.keys) c: <String>{}};
  for (final set in owners.values) {
    if (set.length < 2) continue;
    for (final a in set) {
      neighbors[a]!.addAll(set.where((b) => b != a));
    }
  }
  final order = shapes.keys.toList()
    ..sort((a, b) {
      final d = neighbors[b]!.length.compareTo(neighbors[a]!.length);
      return d != 0 ? d : a.compareTo(b);
    });
  final colors = <String, int>{};
  for (final c in order) {
    final used = {for (final n in neighbors[c]!) ?colors[n]};
    var k = 0;
    while (used.contains(k)) {
      k++;
    }
    // 이웃이 다 다른 색을 써도 6색이면 대부분 충분하다. 넘치면 겹침을 허용한다.
    colors[c] = k % _colorCount;
  }
  final conflicts = [
    for (final c in shapes.keys)
      for (final n in neighbors[c]!)
        if (c.compareTo(n) < 0 && colors[c] == colors[n]) '$c-$n',
  ];

  final json = {
    'v': 1,
    'source': 'Natural Earth (public domain), naturalearthdata.com',
    'aspect': _round(w / h, 6),
    'countries': countries,
    'cities': cities,
    'colors': colors,
  };
  stdout.writeln('나라 색 충돌: ${conflicts.isEmpty ? '없음' : conflicts}');
  await File('assets/world/cities.json').writeAsString(jsonEncode(json));

  // ---------------- 아이콘 지구본 (정사 투영) ----------------
  final globe = <List<double>>[];
  for (final f in _features(land)) {
    for (final ring in _outerRings(f['geometry'] as Map<String, dynamic>)) {
      if (ring.every((c) => c[1] < -58)) continue; // 남극
      final clipped = _orthoClip(ring, _globeLon, _globeLat);
      if (clipped == null) continue;
      final simple = _simplify(clipped, 0.006);
      if (simple.length < 4 || _area(simple).abs() < 0.0008) continue;
      globe.add([
        for (final q in simple) ...[q.x, q.y],
      ]);
    }
  }
  final pts = Int16List.fromList([
    for (final r in globe) ...[
      r.length ~/ 2,
      ...r.map((v) => (v * 10000).round()),
    ],
  ]);
  final b64 = base64Encode(pts.buffer.asUint8List());
  await File('lib/widgets/brand/globe_land.g.dart').writeAsString('''
// 생성 파일. 직접 고치지 않는다: dart run tool/gen_world.dart <GeoJSON 폴더>
// Natural Earth 110m 육지(퍼블릭 도메인)를 ($_globeLon°E, $_globeLat°N) 중심 정사 투영한 윤곽.
// 형식: Int16 리틀 엔디언 [점 수 n, x0, y0, …, x(n-1), y(n-1)] 반복. 좌표 = 단위원 × 10000, y 위쪽.
const globeLandData =
    '$b64';
''');

  stdout.writeln(
    'map.bin: ${shapes.length}개 나라, 점 $points개, ${mapFile.lengthSync()}바이트\n'
    'cities.json: 도시 ${cities.length}개, 나라 ${countries.length}개\n'
    'globe_land.g.dart: 윤곽 ${globe.length}개, 점 ${pts.length}개 값',
  );
}

Iterable<Map<String, dynamic>> _features(Map<String, dynamic> fc) =>
    (fc['features'] as List).cast<Map<String, dynamic>>();

/// Polygon·MultiPolygon 의 바깥 고리. 구멍(호수)은 110m 에서 거의 없고 지도에서 무시한다.
Iterable<List<List<double>>> _outerRings(Map<String, dynamic> g) sync* {
  List<List<double>> ring(Object r) => [
    for (final c in r as List)
      [((c as List)[0] as num).toDouble(), (c[1] as num).toDouble()],
  ];
  switch (g['type']) {
    case 'Polygon':
      yield ring((g['coordinates'] as List).first as Object);
    case 'MultiPolygon':
      for (final poly in g['coordinates'] as List) {
        yield ring((poly as List).first as Object);
      }
  }
}

/// Equal Earth (Šavrič·Patterson·Jenny 2018). d3-geo 의 equalEarthRaw 와 같은 식. y 위쪽.
math.Point<double> _equalEarth(double lonDeg, double latDeg) {
  const a1 = 1.340264, a2 = -0.081106, a3 = 0.000893, a4 = 0.003796;
  final m = math.sqrt(3) / 2;
  final lam = lonDeg * math.pi / 180, phi = latDeg * math.pi / 180;
  final l = math.asin(m * math.sin(phi));
  final l2 = l * l, l6 = l2 * l2 * l2;
  return math.Point(
    lam * math.cos(l) / (m * (a1 + 3 * a2 * l2 + l6 * (7 * a3 + 9 * a4 * l2))),
    l * (a1 + a2 * l2 + l6 * (a3 + a4 * l2)),
  );
}

/// 정사 투영 + 지평선 자르기. 보이지 않는 구간은 지평선(단위원) 호로 잇는다.
/// 전부 안 보이면 null.
List<math.Point<double>>? _orthoClip(
  List<List<double>> ring,
  double lon0,
  double lat0,
) {
  final l0 = lon0 * math.pi / 180, p0 = lat0 * math.pi / 180;
  // 시선 방향 단위 벡터.
  final cx = math.cos(p0) * math.cos(l0);
  final cy = math.cos(p0) * math.sin(l0);
  final cz = math.sin(p0);
  // 화면 x(동쪽), y(북쪽) 축.
  final ex = [-math.sin(l0), math.cos(l0), 0.0];
  final ny = [
    -math.sin(p0) * math.cos(l0),
    -math.sin(p0) * math.sin(l0),
    math.cos(p0),
  ];

  List<double> vec(List<double> c) {
    final lam = c[0] * math.pi / 180, phi = c[1] * math.pi / 180;
    return [
      math.cos(phi) * math.cos(lam),
      math.cos(phi) * math.sin(lam),
      math.sin(phi),
    ];
  }

  double dotC(List<double> v) => v[0] * cx + v[1] * cy + v[2] * cz;
  math.Point<double> proj(List<double> v) => math.Point(
    v[0] * ex[0] + v[1] * ex[1] + v[2] * ex[2],
    v[0] * ny[0] + v[1] * ny[1] + v[2] * ny[2],
  );

  final vs = [for (final c in ring) vec(c)];
  if (vs.every((v) => dotC(v) < 0)) return null;

  final out = <math.Point<double>>[];
  math.Point<double>? exit;
  void arcTo(math.Point<double> to) {
    final from = exit!;
    var a = math.atan2(from.y, from.x);
    final b = math.atan2(to.y, to.x);
    var d = b - a;
    while (d > math.pi) {
      d -= 2 * math.pi;
    }
    while (d < -math.pi) {
      d += 2 * math.pi;
    }
    final steps = (d.abs() / 0.08).ceil();
    for (var k = 1; k < steps; k++) {
      a += d / steps;
      out.add(math.Point(math.cos(a), math.sin(a)));
    }
  }

  math.Point<double> horizon(List<double> p, List<double> q) {
    final dp = dotC(p), dq = dotC(q);
    final t = dp / (dp - dq);
    final v = [for (var k = 0; k < 3; k++) p[k] + (q[k] - p[k]) * t];
    final n = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    final h = proj([v[0] / n, v[1] / n, v[2] / n]);
    final r = math.sqrt(h.x * h.x + h.y * h.y);
    return math.Point(h.x / r, h.y / r);
  }

  // 보이는 점에서 시작하도록 회전한다.
  final start = vs.indexWhere((v) => dotC(v) >= 0);
  final n = vs.length;
  for (var k = 0; k <= n; k++) {
    final cur = vs[(start + k) % n];
    final prev = vs[(start + k - 1 + n) % n];
    final visCur = dotC(cur) >= 0, visPrev = dotC(prev) >= 0;
    if (k > 0 && visPrev && !visCur) {
      final e = horizon(prev, cur);
      out.add(e);
      exit = e;
    } else if (k > 0 && !visPrev && visCur) {
      final s = horizon(prev, cur);
      if (exit != null) arcTo(s);
      out.add(s);
      exit = null;
    }
    if (visCur && k < n) out.add(proj(cur));
  }
  return out;
}

/// Douglas–Peucker (닫힌 고리는 시작점을 고정).
List<math.Point<double>> _simplify(List<math.Point<double>> pts, double eps) {
  if (pts.length < 4) return pts;
  final keep = List<bool>.filled(pts.length, false)
    ..[0] = true
    ..[pts.length - 1] = true;
  void rec(int a, int b) {
    var maxD = 0.0;
    var idx = -1;
    final pa = pts[a], pb = pts[b];
    final dx = pb.x - pa.x, dy = pb.y - pa.y;
    final len = math.sqrt(dx * dx + dy * dy);
    for (var i = a + 1; i < b; i++) {
      final p = pts[i];
      final d = len == 0
          ? math.sqrt(math.pow(p.x - pa.x, 2) + math.pow(p.y - pa.y, 2))
          : ((p.x - pa.x) * dy - (p.y - pa.y) * dx).abs() / len;
      if (d > maxD) {
        maxD = d;
        idx = i;
      }
    }
    if (idx != -1 && maxD > eps) {
      keep[idx] = true;
      rec(a, idx);
      rec(idx, b);
    }
  }

  // 시작점에서 가장 먼 점으로 두 갈래로 나눈다.
  var far = 0;
  var farD = -1.0;
  for (var i = 1; i < pts.length; i++) {
    final d =
        math.pow(pts[i].x - pts[0].x, 2) + math.pow(pts[i].y - pts[0].y, 2);
    if (d > farD) {
      farD = d.toDouble();
      far = i;
    }
  }
  keep[far] = true;
  rec(0, far);
  rec(far, pts.length - 1);
  return [
    for (var i = 0; i < pts.length; i++)
      if (keep[i]) pts[i],
  ];
}

double _area(List<math.Point<double>> r) {
  var s = 0.0;
  for (var i = 0; i < r.length; i++) {
    final a = r[i], b = r[(i + 1) % r.length];
    s += a.x * b.y - b.x * a.y;
  }
  return s / 2;
}

Uint8List _u16(int v) =>
    (ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List();

double _round(double v, int digits) {
  final f = math.pow(10, digits);
  return (v * f).round() / f;
}

String? _iso2(Object? v) =>
    v is String && RegExp(r'^[A-Z]{2}$').hasMatch(v) ? v : null;

String _slug(String name) {
  final s = name
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9]+"), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.length > 30 ? s.substring(0, 30).replaceAll(RegExp(r'-+$'), '') : s;
}

String _uniqueId(String slug, String country, Set<String> used) {
  var id = '$slug-$country';
  for (var k = 2; used.contains(id); k++) {
    id = '$slug-$country-$k';
  }
  used.add(id);
  return id;
}

/// 영어(`en`) + 영어와 다른 앱 언어 이름.
Map<String, String> _names(Map<String, dynamic> p, String en) => {
  'en': en,
  for (final MapEntry(key: lang, value: suffix) in _langs.entries)
    if ((p['NAME_$suffix'] as String?)?.trim() case final v?
        when v.isNotEmpty && v != en)
      lang: v,
};

/// 도시 이름에서 행정 접미사를 뗀다 (서울특별시 → 서울, 上海市 → 上海, 東京都 → 東京).
Map<String, String> _cityNames(Map<String, dynamic> p, String en) {
  final n = _names(p, en);
  String cut(String v, String suffix) =>
      v.endsWith(suffix) && v.length - suffix.length >= 2
      ? v.substring(0, v.length - suffix.length)
      : v;
  final zh = n['zh'] ?? '', ja = n['ja'] ?? '';
  // 한자권: 특별시·광역시·직할시 → 市 → (일본어) 都 순서로 하나만 뗀다.
  const cjk = [
    '特別市',
    '特别市',
    '広域市',
    '廣域市',
    '广域市',
    '直轄市',
    '直辖市',
    '広域',
    '廣域',
    '广域',
  ];
  // 원본 zh 에 '市' 없이 '…廣域' 으로 끝나는 이름이 있다 (仁川廣域).
  for (final l in ['zh', 'zh_Hant', 'ja']) {
    final v = n[l];
    if (v == null) continue;
    var k = v;
    for (final s in cjk) {
      k = cut(k, s);
    }
    if (k == v) k = cut(k, '市');
    if (k == v && l == 'ja') k = cut(k, '都');
    if (k != v) stdout.writeln('  $l: $v → $k');
    n[l] = k;
  }
  if (n['ko'] case final v?) {
    var k = v;
    for (final s in ['특별자치시', '특별시', '광역시', '직할시']) {
      k = cut(k, s);
    }
    // "쿠웨이트 시" 처럼 띄어 쓴 시는 이름의 일부다.
    final spaced = v.endsWith(' 시');
    if (k == v && !spaced && (zh.endsWith('市') || ja.endsWith('市'))) {
      k = cut(k, '시');
    }
    if (k == v && ja.endsWith('都')) k = cut(k, '도');
    if (k != v) stdout.writeln('  ko: $v → $k');
    n['ko'] = k;
  }
  n.removeWhere((l, v) => l != 'en' && v == en);
  return n;
}
