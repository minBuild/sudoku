import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';

import 'globe_land.g.dart';

/// [BrandMarkStyle.onPrimary] 는 파란 바탕(런처 아이콘), [BrandMarkStyle.onTint] 는 앱 안 연한 바탕.
enum BrandMarkStyle { onPrimary, onTint }

/// 지구본 브랜드 마크: 바다 원판 + 대륙 + 스도쿠 3×3 칸선(투명하게 뚫음) + 가운데 앰버 점.
/// 글자는 그리지 않는다. 앱 로고와 런처 아이콘 PNG(test/tool/render_icon_test.dart)가 같이 쓴다.
class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter({
    required this.style,
    this.glyphFraction = 0.60,
    this.background,
    this.backgroundRadiusFraction = 0,
    this.centerColor,
  });

  final BrandMarkStyle style;

  /// 캔버스 짧은 변 대비 지구본 지름 G.
  final double glyphFraction;

  /// null 이면 투명.
  final Color? background;

  /// 배경 모서리 반지름 / 짧은 변.
  final double backgroundRadiusFraction;

  /// 가운데 점 색을 바꾼다 (모노크롬 아이콘은 흰색).
  final Color? centerColor;

  /// 칸선 두께 / 반지름.
  static const lineFraction = 0.075;

  /// 가운데 점 반지름 / 반지름.
  static const dotFraction = 0.17;

  /// 점 둘레 뚫린 고리 반지름 / 점 반지름.
  static const ringFraction = 1.45;

  /// 지구본 중심에서 가장 바깥까지 거리. 어댑티브 안전원 검사용.
  static double outerReach(double g) => g / 2;

  /// 단위원 좌표(y 위쪽)의 육지 윤곽. 한 번만 디코딩한다.
  static final Path _land = _decodeLand();

  static Path _decodeLand() {
    final bytes = base64Decode(globeLandData);
    final v = Int16List.view(
      bytes.buffer,
      bytes.offsetInBytes,
      bytes.length ~/ 2,
    );
    final path = Path()..fillType = PathFillType.nonZero;
    var i = 0;
    while (i < v.length) {
      final n = v[i++];
      for (var k = 0; k < n; k++) {
        final x = v[i++] / 10000, y = -v[i++] / 10000;
        k == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      path.close();
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (background case final bg?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(side * backgroundRadiusFraction),
        ),
        Paint()..color = bg,
      );
    }

    final r = side * glyphFraction / 2;
    final c = size.center(Offset.zero);
    final disc = Rect.fromCircle(center: c, radius: r);
    final (ocean, land, amber) = switch (style) {
      BrandMarkStyle.onPrimary => (
        const Color(0x2EFFFFFF),
        const Color(0xFFFFFFFF),
        const Color(0xFFFFC94D),
      ),
      BrandMarkStyle.onTint => (
        const Color(0x263B5BDB),
        const Color(0xFF3B5BDB),
        const Color(0xFFF59F00),
      ),
    };

    // 칸선은 레이어 안에서 clear 로 뚫어 바탕(파랑·투명·연한 색)이 보이게 한다.
    canvas.saveLayer(disc.inflate(1), Paint());
    final aa = Paint()..isAntiAlias = true;
    canvas.drawCircle(c, r, aa..color = ocean);
    canvas.save();
    canvas.clipPath(Path()..addOval(disc));
    canvas.translate(c.dx, c.dy);
    canvas.scale(r);
    canvas.drawPath(_land, Paint()..color = land);
    canvas.restore();

    final cut = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = r * lineFraction
      ..style = PaintingStyle.stroke;
    // 지름을 셋으로 나누는 선: 중심에서 ±r/3.
    for (final t in const [-1 / 3, 1 / 3]) {
      canvas.drawLine(
        Offset(c.dx + t * r, c.dy - r),
        Offset(c.dx + t * r, c.dy + r),
        cut,
      );
      canvas.drawLine(
        Offset(c.dx - r, c.dy + t * r),
        Offset(c.dx + r, c.dy + t * r),
        cut,
      );
    }
    // 점 둘레도 뚫어 흰 대륙 위에서도 앰버 점이 또렷하게 보이게 한다.
    canvas.drawCircle(
      c,
      r * dotFraction * ringFraction,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    canvas.drawCircle(
      c,
      r * dotFraction,
      Paint()
        ..isAntiAlias = true
        ..color = centerColor ?? amber,
    );
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.style != style ||
      old.glyphFraction != glyphFraction ||
      old.background != background ||
      old.backgroundRadiusFraction != backgroundRadiusFraction ||
      old.centerColor != centerColor;
}
