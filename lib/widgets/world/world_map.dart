import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../services/world/map_art.dart';
import '../../services/world/world_data.dart';
import '../../theme/app_theme.dart';

/// 지도 색 토큰. 게임 지도처럼 밝은 바다와 파스텔 나라색.
abstract final class WorldMapColors {
  static const seaTop = Color(0xFF9ED9F9);
  static const seaBottom = Color(0xFF5FA8E8);

  /// 지도 바깥(뷰포트) 배경.
  static const sea = Color(0xFF7DBFF0);
  static const wave = Color(0x59FFFFFF);
  static const coast = Color(0xFF3A74BC);
  static const landShadow = Color(0x66285E9E);
  static const border = Color(0xE6FFFFFF);

  /// 이웃 나라끼리 다른 색 (`WorldData.ringColors`).
  static const lands = [
    Color(0xFFFFE08A),
    Color(0xFFB8E58C),
    Color(0xFFFFBDA8),
    Color(0xFFCBBDFF),
    Color(0xFF98E2CC),
    Color(0xFFFFCFE4),
  ];

  static const city = AppTheme.primary;
  static const played = Color(0xFF12B886);
  static const champ = Color(0xFFF59F00);
  static const label = Color(0xFF1F2937);
}

/// 지도를 특정 도시로 옮긴다.
class WorldMapController extends ChangeNotifier {
  City? _target;
  double? _scale;

  void focus(City c, {double? scale}) {
    _target = c;
    _scale = scale;
    notifyListeners();
  }
}

/// 확대·이동 가능한 세계 지도. 바다 물결·떠다니는 구름·랜드마크를 그리고,
/// 도시 표시(점·깃발·왕관·핀)는 화면에서 늘 같은 크기로 그린다.
///
/// 지도 높이를 화면 높이에 맞추고(세로 화면에서는 좌우로 넓다) 좌우로 이동한다.
class WorldMap extends StatefulWidget {
  const WorldMap({
    super.key,
    required this.data,
    required this.lang,
    required this.onCityTap,
    this.selected,
    this.champ = const {},
    this.played = const {},
    this.controller,
    this.initial,
  });

  final WorldData data;

  /// 라벨 언어 ([worldLang]).
  final String lang;
  final ValueChanged<City> onCityTap;
  final String? selected;

  /// 내가 1등인 도시 ID.
  final Set<String> champ;

  /// 이번 달 도전한 도시 ID.
  final Set<String> played;
  final WorldMapController? controller;

  /// 처음 화면 가운데 둘 도시.
  final City? initial;

  static const minScale = 1.0;
  static const maxScale = 8.0;

  /// 구름이 흐르고 핀이 튀는 애니메이션. 위젯 테스트는 끈다(pumpAndSettle 이 끝나도록).
  static bool animate = true;

  @override
  State<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends State<WorldMap> with TickerProviderStateMixin {
  final _tc = TransformationController();
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// 구름·핀 시계. 한 바퀴 [_clockPeriod].
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: _clockPeriod,
  );
  static const _clockPeriod = Duration(seconds: 120);

  /// 육지 선 굵기를 확대에 맞추려고 배율을 단계로 나눈 값.
  final _zoomStep = ValueNotifier<int>(0);
  final _paths = _LandPaths();
  Animation<Matrix4>? _tween;
  Size _content = Size.zero;
  Size _viewport = Size.zero;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onFocus);
    _fly.addListener(() {
      if (_tween case final t?) _tc.value = t.value;
    });
    _tc.addListener(_onTransform);
    MapArt.ensure();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !WorldMap.animate || MediaQuery.of(context).disableAnimations;
    if (still) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void didUpdateWidget(WorldMap old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_onFocus);
      widget.controller?.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onFocus);
    _fly.dispose();
    _clock.dispose();
    _tc.dispose();
    _zoomStep.dispose();
    super.dispose();
  }

  double get _scale => _tc.value.getMaxScaleOnAxis();

  void _onTransform() {
    final step = (math.log(_scale) / math.ln2 * 3).round();
    if (step != _zoomStep.value) _zoomStep.value = step;
  }

  Matrix4 _centerOn(City c, double scale) =>
      _centerOnFraction(Offset(c.x, c.y), scale);

  /// 지도 비율 좌표 [f] 를 화면 가운데로 두는 변환. 지도 밖이 보이지 않게 자른다.
  Matrix4 _centerOnFraction(Offset f, double scale) {
    final s = scale.clamp(WorldMap.minScale, WorldMap.maxScale);
    final x = f.dx * _content.width * s, y = f.dy * _content.height * s;
    var tx = _viewport.width / 2 - x, ty = _viewport.height / 2 - y;
    tx = tx.clamp(math.min(0.0, _viewport.width - _content.width * s), 0.0);
    ty = ty.clamp(math.min(0.0, _viewport.height - _content.height * s), 0.0);
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  void _onFocus() {
    final c = widget.controller?._target;
    if (c == null || _content.isEmpty) return;
    final target = _centerOn(
      c,
      widget.controller?._scale ?? math.max(_scale, 2.5),
    );
    _tween = Matrix4Tween(
      begin: _tc.value,
      end: target,
    ).animate(CurvedAnimation(parent: _fly, curve: Curves.easeInOutCubic));
    _fly.forward(from: 0);
  }

  void _onTapUp(TapUpDetails d) {
    final p = d.localPosition;
    final s = _scale;
    final w = widget;
    final shown = MapArt.loaded.value == null
        ? const <String, Rect>{}
        : _visibleLandmarks(w.data, _content, s);
    final hidden = _coverTest(shown, {
      ...shown.keys,
      ...w.champ,
      ...w.played,
      ?w.selected,
    });
    City? nearest(double radius) {
      City? best;
      var bestD = radius;
      for (final c in w.data.cities) {
        final at = Offset(c.x * _content.width, c.y * _content.height);
        if (hidden(c, at)) continue;
        final dx = at.dx - p.dx, dy = at.dy - p.dy;
        final dist = math.sqrt(dx * dx + dy * dy);
        if (dist < bestD) {
          best = c;
          bestD = dist;
        }
      }
      return best;
    }

    // 보이는 랜드마크 그림을 눌러도 그 도시를 고른다 (위에 그려진 것부터).
    City? landmark() {
      for (final id in shown.keys.toList().reversed) {
        if (shown[id]!.contains(p)) return w.data.city(id);
      }
      return null;
    }

    // 보이는 점을 정확히 누르면 그 도시, 아니면 랜드마크, 아니면 가까운 점.
    final c = nearest(12 / s) ?? landmark() ?? nearest(28 / s);
    if (c != null) w.onCityTap(c);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final vw = box.maxWidth, vh = box.maxHeight;
        final aspect = widget.data.aspect;
        // 높이를 맞추되, 넓은 화면에서는 폭을 맞춘다.
        var w = vh * aspect, h = vh;
        if (w < vw) {
          w = vw;
          h = vw / aspect;
        }
        _content = Size(w, h);
        _viewport = Size(vw, vh);
        if (!_placed) {
          _placed = true;
          final start = widget.initial;
          // 시작 도시가 없으면 유럽·아프리카 근처.
          _tc.value = start == null
              ? _centerOnFraction(const Offset(0.53, 0.38), 1)
              : _centerOn(start, 1.6);
          _onTransform();
        }
        final size = Size(w, h);
        return ColoredBox(
          color: WorldMapColors.sea,
          child: InteractiveViewer(
            transformationController: _tc,
            constrained: false,
            minScale: WorldMap.minScale,
            maxScale: WorldMap.maxScale,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: _onTapUp,
              child: SizedBox(
                width: w,
                height: h,
                child: ValueListenableBuilder<MapArt?>(
                  valueListenable: MapArt.loaded,
                  builder: (context, art, _) => Stack(
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(size: size, painter: _SeaPainter()),
                      ),
                      RepaintBoundary(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _zoomStep,
                          builder: (context, step, _) => CustomPaint(
                            size: size,
                            painter: _LandPainter(
                              widget.data,
                              _paths,
                              math.pow(2, step / 3).toDouble(),
                            ),
                          ),
                        ),
                      ),
                      if (art != null)
                        RepaintBoundary(
                          child: CustomPaint(
                            size: size,
                            painter: _CloudPainter(art, _clock, _tc),
                          ),
                        ),
                      CustomPaint(
                        size: size,
                        painter: _CityPainter(
                          data: widget.data,
                          lang: widget.lang,
                          tc: _tc,
                          clock: widget.selected == null ? null : _clock,
                          viewport: Size(vw, vh),
                          selected: widget.selected,
                          champ: widget.champ,
                          played: widget.played,
                          textScale: MediaQuery.textScalerOf(context),
                          rtl: Directionality.of(context) == TextDirection.rtl,
                          art: art,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 랜드마크 그림이 차지하는 영역 (지도 좌표). 받침 가운데가 도시 위치보다 살짝 아래.
Rect _landmarkRect(Offset city, double scale) {
  final px = (52 * math.pow(scale, 0.35)).clamp(48.0, 92.0) / scale;
  return Rect.fromCenter(
    center: city.translate(0, -px * 0.32),
    width: px,
    height: px,
  );
}

/// 이 배율에서 보이는 랜드마크 (도시 ID → 그림 영역). 많이 겹치면 [MapArt.landmarks] 에서
/// 앞선(더 유명한) 것만 남겨, 축소했을 때 어수선하지 않게 한다. 북쪽부터 (= 그리는 순서).
Map<String, Rect> _visibleLandmarks(WorldData data, Size size, double scale) {
  // 핀이 튀는 동안 매 프레임 부르므로 같은 배율이면 지난 결과를 쓴다.
  final key = (data, size, scale);
  if (_landmarkMemo case (final k, final v) when k == key) return v;
  final kept = <String, Rect>{};
  final cores = <Rect>[];
  for (final id in MapArt.landmarks.keys) {
    final c = data.city(id);
    if (c == null) continue;
    final r = _landmarkRect(Offset(c.x * size.width, c.y * size.height), scale);
    // 받침 가장자리끼리 살짝 닿는 정도는 괜찮다.
    final core = r.deflate(r.width * 0.22);
    if (cores.any(core.overlaps)) continue;
    cores.add(core);
    kept[id] = r;
  }
  final ids = kept.keys.toList()
    ..sort((a, b) => kept[a]!.bottom.compareTo(kept[b]!.bottom));
  final result = {for (final id in ids) id: kept[id]!};
  _landmarkMemo = (key, result);
  return result;
}

((WorldData, Size, double), Map<String, Rect>)? _landmarkMemo;

/// 랜드마크 그림 밑에 숨는 도시인지 (그리지도 누르지도 않는다, 확대하면 다시 보인다).
/// [front] 도시(랜드마크 도시·도전·1등·선택)는 늘 보인다.
bool Function(City, Offset) _coverTest(
  Map<String, Rect> landmarks,
  Set<String> front, [
  Rect? view,
]) {
  final cover = [
    for (final r in landmarks.values)
      if (view == null || view.overlaps(r)) r.deflate(r.width * 0.15),
  ];
  return (c, p) => !front.contains(c.id) && cover.any((r) => r.contains(p));
}

/// 스프라이트를 [box] 안에 비율을 지켜 그린다.
void _drawSprite(
  Canvas canvas,
  ui.Image img,
  Rect box, {
  bool flip = false,
  double opacity = 1,
}) {
  final iw = img.width.toDouble(), ih = img.height.toDouble();
  final s = math.min(box.width / iw, box.height / ih);
  final dst = Rect.fromCenter(
    center: box.center,
    width: iw * s,
    height: ih * s,
  );
  final paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = true;
  if (opacity < 1) {
    paint.color = Color.fromRGBO(255, 255, 255, opacity);
  }
  if (flip) {
    canvas.save();
    canvas.translate(dst.center.dx, 0);
    canvas.scale(-1, 1);
    canvas.translate(-dst.center.dx, 0);
  }
  canvas.drawImageRect(img, Rect.fromLTWH(0, 0, iw, ih), dst, paint);
  if (flip) canvas.restore();
}

/// 바다: 위가 밝은 세로 그라데이션 + 흩어진 물결.
class _SeaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [WorldMapColors.seaTop, WorldMapColors.seaBottom],
        ).createShader(rect),
    );
    // 물결: 고정 난수로 늘 같은 자리에.
    var seed = 20261130;
    double next() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed / 0x7fffffff;
    }

    final s = size.width * 0.011;
    final wave = Paint()
      ..color = WorldMapColors.wave
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.0013
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 170; i++) {
      final x = next() * size.width, y = next() * size.height;
      final p = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + s * 0.25, y - s * 0.32, x + s * 0.5, y)
        ..quadraticBezierTo(x + s * 0.75, y - s * 0.32, x + s, y);
      canvas.drawPath(p, wave);
    }
  }

  @override
  bool shouldRepaint(_SeaPainter old) => false;
}

/// 나라 윤곽 Path 캐시 (크기가 바뀔 때만 다시 만든다).
class _LandPaths {
  Size? size;
  WorldData? data;
  Path all = Path();
  final byColor = <int, Path>{};

  void ensure(WorldData d, Size s) {
    if (size == s && identical(data, d)) return;
    size = s;
    data = d;
    all = Path();
    byColor.clear();
    for (var k = 0; k < d.rings.length; k++) {
      final r = d.rings[k];
      final p = Path();
      final n = r.length ~/ 2;
      for (var i = 0; i < n; i++) {
        final x = r[i * 2] * s.width, y = r[i * 2 + 1] * s.height;
        i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      p.close();
      all.addPath(p, Offset.zero);
      final c = k < d.ringColors.length ? d.ringColors[k] : 0;
      (byColor[c] ??= Path()).addPath(p, Offset.zero);
    }
  }
}

/// 육지: 그림자 → 해안선 → 나라별 파스텔 → 흰 국경. 선 굵기는 화면에서 일정하게.
class _LandPainter extends CustomPainter {
  _LandPainter(this.data, this.paths, this.scale);

  final WorldData data;
  final _LandPaths paths;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    paths.ensure(data, size);
    canvas.save();
    canvas.translate(size.width * 0.0012, size.height * 0.005);
    canvas.drawPath(paths.all, Paint()..color = WorldMapColors.landShadow);
    canvas.restore();
    canvas.drawPath(
      paths.all,
      Paint()
        ..color = WorldMapColors.coast
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 / scale
        ..strokeJoin = StrokeJoin.round,
    );
    for (final MapEntry(key: c, value: p) in paths.byColor.entries) {
      canvas.drawPath(
        p,
        Paint()..color = WorldMapColors.lands[c % WorldMapColors.lands.length],
      );
    }
    canvas.drawPath(
      paths.all,
      Paint()
        ..color = WorldMapColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1 / scale
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LandPainter old) =>
      old.scale != scale || !identical(old.data, data);
}

/// 천천히 동쪽으로 흐르는 구름. 많이 확대하면 옅어진다.
class _CloudPainter extends CustomPainter {
  _CloudPainter(this.art, this.clock, this.tc)
    : super(repaint: Listenable.merge([clock, tc]));

  final MapArt art;
  final AnimationController clock;
  final TransformationController tc;

  /// (시작 x, y, 크기, 스프라이트, 속도)
  static const _clouds = [
    (0.08, 0.17, 1.0, 'cloud1', 1.0),
    (0.31, 0.56, 0.8, 'cloud2', 0.8),
    (0.55, 0.11, 1.1, 'cloud2', 1.1),
    (0.73, 0.63, 0.9, 'cloud1', 0.9),
    (0.89, 0.31, 0.7, 'cloud1', 1.2),
    (0.46, 0.86, 0.9, 'cloud2', 0.7),
    (0.02, 0.74, 0.8, 'cloud2', 1.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = tc.value.getMaxScaleOnAxis();
    // 장식이라 도시를 가리지 않게 옅게, 확대할수록 더 옅게.
    final opacity = (0.8 - s * 0.2).clamp(0.0, 0.58);
    if (opacity < 0.05) return;
    final t = clock.value;
    for (final (x0, y, k, sprite, speed) in _clouds) {
      final img = art[sprite];
      if (img == null) continue;
      final cw = size.width * 0.075 * k;
      // 한 바퀴(120초)에 지도 폭의 [speed] 배만큼 흐르고 양 끝에서 이어진다.
      final x = ((x0 + t * speed) % 1.12 - 0.06) * size.width;
      _drawSprite(
        canvas,
        img,
        Rect.fromCenter(
          center: Offset(x, y * size.height),
          width: cw,
          height: cw * 0.7,
        ),
        opacity: opacity,
      );
    }
  }

  @override
  bool shouldRepaint(_CloudPainter old) => !identical(old.art, art);
}

class _CityPainter extends CustomPainter {
  _CityPainter({
    required this.data,
    required this.lang,
    required this.tc,
    required this.clock,
    required this.viewport,
    required this.selected,
    required this.champ,
    required this.played,
    required this.textScale,
    required this.rtl,
    required this.art,
  }) : super(repaint: Listenable.merge([tc, MapArt.landmarkLoads, ?clock]));

  final WorldData data;
  final String lang;
  final TransformationController tc;

  /// 선택한 도시의 핀이 튀는 시계. 선택이 없으면 null(매 프레임 다시 그리지 않음).
  final AnimationController? clock;
  final Size viewport;
  final String? selected;
  final Set<String> champ;
  final Set<String> played;
  final TextScaler textScale;
  final bool rtl;
  final MapArt? art;

  static final _labels = <String, TextPainter>{};

  TextPainter _label(City c, bool bold) {
    final key = '$lang|${c.id}|$bold|${textScale.scale(11)}';
    return _labels[key] ??= TextPainter(
      text: TextSpan(
        text: c.name(lang),
        style: TextStyle(
          fontSize: 11,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: WorldMapColors.label,
        ),
      ),
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textScaler: textScale,
      maxLines: 1,
    )..layout(maxWidth: 160);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = tc.value;
    final s = m.getMaxScaleOnAxis();
    final tx = m.storage[12], ty = m.storage[13];
    // 화면에 보이는 지도 영역 (지도 좌표).
    final view = Rect.fromLTWH(
      -tx / s,
      -ty / s,
      viewport.width / s,
      viewport.height / s,
    ).inflate(60 / s);
    final a = art;
    Offset at(City c) => Offset(c.x * size.width, c.y * size.height);

    // 2) 도시 점과 랜드마크. 겹치는 랜드마크는 덜 유명한 쪽을 숨기고(확대하면 보인다), 다른
    //    도시 점은 그림 밑에 둔다. 랜드마크 도시·도전·1등·선택한 도시 점은 그림 위에 그린다.
    a?.nextFrame();
    final landmarks = a == null
        ? const <String, Rect>{}
        : _visibleLandmarks(data, size, s);
    final front = {...landmarks.keys, ...champ, ...played, ?selected};
    final hidden = _coverTest(landmarks, front, view);
    final halo = Paint()..color = Colors.white;
    final dot = Paint()..isAntiAlias = true;
    final shadow = Paint()..color = const Color(0x33000000);
    void drawDot(City c, Offset p) {
      final isChamp = champ.contains(c.id);
      final isPlayed = played.contains(c.id);
      final r = (c.capital || c.rank < 60 ? 4.6 : 3.6) / s;
      dot.color = isChamp
          ? WorldMapColors.champ
          : isPlayed
          ? WorldMapColors.played
          : WorldMapColors.city;
      canvas.drawCircle(p.translate(0, 1 / s), r + 1.6 / s, shadow);
      canvas.drawCircle(p, r + 1.6 / s, halo);
      canvas.drawCircle(p, r, dot);
    }

    // 중요도가 낮은 도시부터 그려 큰 도시가 위에 오게 한다.
    void dots({required bool top}) {
      for (var i = data.cities.length - 1; i >= 0; i--) {
        final c = data.cities[i];
        final p = at(c);
        if (front.contains(c.id) != top || !view.contains(p) || hidden(c, p)) {
          continue;
        }
        drawDot(c, p);
      }
    }

    dots(top: false);
    for (final MapEntry(key: id, value: r) in landmarks.entries) {
      final img = a?.landmark(MapArt.landmarks[id]!);
      if (img == null || !view.overlaps(r)) continue;
      _drawSprite(canvas, img, r);
    }
    dots(top: true);

    // 4) 깃발(도전함)·왕관(내가 1등).
    if (a != null) {
      final flag = a['flag'], crown = a['crown'];
      for (final c in data.cities) {
        final p = at(c);
        if (!view.contains(p)) continue;
        if (champ.contains(c.id) && crown != null) {
          final w = 24 / s;
          // 랜드마크가 있으면 그 위에 씌운다.
          final lm = landmarks[c.id];
          final top = lm != null ? lm.top - 4 / s : p.dy - 13 / s;
          _drawSprite(
            canvas,
            crown,
            Rect.fromCenter(center: Offset(p.dx, top), width: w, height: w),
          );
        } else if (played.contains(c.id) && flag != null) {
          final w = 18 / s;
          _drawSprite(
            canvas,
            flag,
            Rect.fromLTWH(p.dx - 1 / s, p.dy - w - 2 / s, w, w),
          );
        }
      }
    }

    // 5) 선택한 도시: 통통 튀는 핀.
    if (selected case final id?) {
      if (data.city(id) case final c?) {
        final p = at(c);
        final pin = a?['pin'];
        final phase = (clock?.value ?? 0) * 120 * 1.4;
        final bounce = (math.sin(phase * math.pi)).abs() * 7;
        canvas.drawOval(
          Rect.fromCenter(center: p, width: 16 / s, height: 6 / s),
          Paint()..color = const Color(0x44000000),
        );
        if (pin != null) {
          final w = 34 / s;
          _drawSprite(
            canvas,
            pin,
            Rect.fromLTWH(p.dx - w / 2, p.dy - w - bounce / s, w, w),
          );
        } else {
          canvas.drawCircle(
            p,
            11 / s,
            Paint()
              ..color = AppTheme.primary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 / s,
          );
        }
      }
    }

    // 6) 라벨: 중요한 도시부터, 겹치지 않게 말풍선으로. 화면 크기는 확대와 무관하게 같다.
    if (s < 1.15) return;
    final placed = <Rect>[];
    // 다른 도시 라벨이 랜드마크 그림을 가리지 않게 가운데를 비워 둔다.
    final reserved = {
      for (final MapEntry(key: id, value: r) in landmarks.entries)
        id: r.deflate(r.width * 0.22),
    };
    var labels = 0;
    final pill = Paint()..color = const Color(0xEFFFFFFF);
    final pillBorder = Paint()
      ..color = const Color(0x22000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s;
    for (final c in data.cities) {
      if (labels >= 50) break;
      final p = at(c);
      if (!view.contains(p) || hidden(c, p)) continue;
      final bold = c.id == selected || champ.contains(c.id);
      final tp = _label(c, bold);
      final padX = 5 / s, padY = 2 / s;
      final w = tp.width / s + padX * 2, h = tp.height / s + padY * 2;
      bool free(Rect r) =>
          !placed.any((o) => o.overlaps(r.inflate(2 / s))) &&
          !reserved.entries.any((e) => e.key != c.id && e.value.overlaps(r));
      // 점 오른쪽, 막히면 왼쪽.
      final right = Rect.fromLTWH(p.dx + 7 / s, p.dy - h / 2, w, h);
      final left = right.translate(-w - 14 / s, 0);
      final rect = free(right) ? right : (free(left) ? left : null);
      if (rect == null) continue;
      placed
        ..add(rect)
        // 라벨을 단 도시의 점은 나중 라벨이 덮지 않게.
        ..add(Rect.fromCircle(center: p, radius: 5 / s));
      labels++;
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));
      canvas.drawRRect(rr, pill);
      canvas.drawRRect(rr, pillBorder);
      canvas.save();
      canvas.translate(rect.left + padX, rect.top + padY);
      canvas.scale(1 / s);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CityPainter old) =>
      old.data != data ||
      old.lang != lang ||
      old.selected != selected ||
      old.champ != champ ||
      old.played != played ||
      old.viewport != viewport ||
      old.textScale != textScale ||
      !identical(old.art, art);
}
