// AI 로 만든 3×3 스프라이트 시트(단색 배경)를 칸별 투명 PNG 로 자른다. 평소에는 skip 된다.
//   $env:SLICE_SHEET='<시트.png>'; $env:SLICE_KEY='green'|'magenta'; $env:SLICE_NAMES='a,b,c,d,e,f,g,h,i'
//   $env:SLICE_OUT='assets/world/art'; flutter test test/tool/slice_sprites_test.dart
// 이름이 '-' 인 칸은 건너뛴다. 칸마다 가운데 그림과 이어진 부분만 남긴다(옆 칸 조각 제거).
// SLICE_PNG8=1 이면 256색 팔레트 PNG 로 쓴다(크기 1/3~1/4). SLICE_SIZE 는 긴 변 최대 픽셀(기본 256).
// 생성기가 칸 사이에 선을 그었으면 SLICE_ERASE_GRID=<픽셀> 로 칸 경계 양쪽을 지운다.
// 이미 만든 PNG 다시 쓰기: SLICE_REPACK=<폴더> [SLICE_PREFIX=lm_] SLICE_SIZE=192 → 줄이고 팔레트 PNG 로 덮어쓴다.
// SLICE_GRID=1 이면 한 장에 그림 하나. SLICE_ISOLATE=0 이면 떨어진 조각도 남긴다(옆 칸 조각이 없을 때). 오른쪽 아래 모서리의 생성기 표시(반짝이)는 지운다.
@Tags(['tool'])
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// 배경색에 가까울수록 1. 크로마 키 정도.
double _keyness(int r, int g, int b, String key) {
  final v = switch (key) {
    // 초록: g 가 r·b 보다 얼마나 큰가.
    'green' => g - math.max(r, b),
    // 마젠타: r·b 가 g 보다 얼마나 크고, r 과 b 가 비슷한가.
    _ => math.min(r, b) - g - (r - b).abs() ~/ 2,
  };
  // 60 이하는 그림, 140 이상은 배경, 사이는 부드럽게.
  return ((v - 60) / 80).clamp(0.0, 1.0);
}

Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

Future<Uint8List> _encode(Uint8List rgba, int w, int h) async {
  final buf = await ui.ImmutableBuffer.fromUint8List(rgba);
  final desc = ui.ImageDescriptor.raw(
    buf,
    width: w,
    height: h,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await desc.instantiateCodec();
  final img = (await codec.getNextFrame()).image;
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  }
  return c ^ 0xFFFFFFFF;
}

/// 곧은 알파 RGBA → 팔레트 PNG (최대 256색, 색마다 알파). median cut 으로 색을 고르고
/// 가장 가까운 색으로 칠한다. 만화풍 그림은 32비트 PNG 의 1/3~1/4 크기가 된다.
Uint8List _png8(Uint8List rgba, int w, int h) {
  final n = w * h;
  int at(int i, int c) => rgba[i * 4 + c];
  // 거의 투명한 점은 0번(완전 투명)으로.
  final solid = [
    for (var i = 0; i < n; i++)
      if (rgba[i * 4 + 3] >= 8) i,
  ];
  final boxes = <List<int>>[if (solid.isNotEmpty) solid];
  while (boxes.length < 255) {
    var pick = -1, axis = 0;
    var best = 0.0;
    for (var b = 0; b < boxes.length; b++) {
      final box = boxes[b];
      if (box.length < 2) continue;
      for (var c = 0; c < 4; c++) {
        var lo = 255, hi = 0;
        for (final i in box) {
          final v = at(i, c);
          if (v < lo) lo = v;
          if (v > hi) hi = v;
        }
        final score = (hi - lo) * math.sqrt(box.length);
        if (score > best) {
          best = score;
          pick = b;
          axis = c;
        }
      }
    }
    if (pick < 0) break;
    final box = boxes.removeAt(pick)..sort((a, b) => at(a, axis) - at(b, axis));
    final mid = box.length ~/ 2;
    boxes
      ..add(box.sublist(0, mid))
      ..add(box.sublist(mid));
  }
  // 팔레트: 0번은 투명, 나머지는 상자 평균.
  final pal = <List<int>>[
    const [0, 0, 0, 0],
    for (final box in boxes)
      [
        for (var c = 0; c < 4; c++)
          (box.fold<int>(0, (sum, i) => sum + at(i, c)) / box.length).round(),
      ],
  ];
  final index = Uint8List(n);
  final cache = <int, int>{};
  for (final i in solid) {
    final r = at(i, 0), g = at(i, 1), b = at(i, 2), a = at(i, 3);
    index[i] = cache[(r << 24) | (g << 16) | (b << 8) | a] ??= () {
      var bi = 1, bd = 1 << 40;
      for (var p = 1; p < pal.length; p++) {
        final q = pal[p];
        final dr = q[0] - r, dg = q[1] - g, db = q[2] - b, da = q[3] - a;
        final d = dr * dr + dg * dg + db * db + 2 * da * da;
        if (d < bd) {
          bd = d;
          bi = p;
        }
      }
      return bi;
    }();
  }
  // PNG: IHDR(색 형식 3) · PLTE · tRNS · IDAT(줄마다 필터 0) · IEND.
  final out = BytesBuilder();
  out.add(const [137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    out
      ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
      ..add(body)
      ..add((ByteData(4)..setUint32(0, _crc32(body))).buffer.asUint8List());
  }

  chunk(
    'IHDR',
    (ByteData(13)
          ..setUint32(0, w)
          ..setUint32(4, h)
          ..setUint8(8, 8)
          ..setUint8(9, 3))
        .buffer
        .asUint8List(),
  );
  chunk('PLTE', [for (final q in pal) ...q.sublist(0, 3)]);
  chunk('tRNS', [for (final q in pal) q[3]]);
  final raw = Uint8List(h * (w + 1));
  for (var y = 0; y < h; y++) {
    raw.setRange(y * (w + 1) + 1, (y + 1) * (w + 1), index, y * w);
  }
  chunk('IDAT', ZLibCodec(level: 9).encode(raw));
  chunk('IEND', const []);
  return out.toBytes();
}

/// [src] 의 (x0,y0,w,h) 영역을 [scale] 배로 줄인다 (상자 평균, 알파 가중).
Uint8List _downscale(
  Uint8List src,
  int sw,
  int x0,
  int y0,
  int w,
  int h,
  int ow,
  int oh,
) {
  final out = Uint8List(ow * oh * 4);
  for (var oy = 0; oy < oh; oy++) {
    for (var ox = 0; ox < ow; ox++) {
      final sx0 = x0 + ox * w ~/ ow, sx1 = x0 + math.max(1, (ox + 1) * w ~/ ow);
      final sy0 = y0 + oy * h ~/ oh, sy1 = y0 + math.max(1, (oy + 1) * h ~/ oh);
      double r = 0, g = 0, b = 0, a = 0;
      var n = 0;
      for (var y = sy0; y < math.max(sy1, sy0 + 1); y++) {
        for (var x = sx0; x < math.max(sx1, sx0 + 1); x++) {
          final i = (y * sw + x) * 4;
          final al = src[i + 3] / 255;
          r += src[i] * al;
          g += src[i + 1] * al;
          b += src[i + 2] * al;
          a += al;
          n++;
        }
      }
      final o = (oy * ow + ox) * 4;
      if (a > 0) {
        out[o] = (r / a).round().clamp(0, 255);
        out[o + 1] = (g / a).round().clamp(0, 255);
        out[o + 2] = (b / a).round().clamp(0, 255);
      }
      out[o + 3] = (a / n * 255).round().clamp(0, 255);
    }
  }
  return out;
}

void main() {
  final env = Platform.environment;
  final sheet = env['SLICE_SHEET'];
  final repack = env['SLICE_REPACK'];
  final png8 = env['SLICE_PNG8'] == '1';

  test('스프라이트 시트 자르기', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final key = env['SLICE_KEY'] ?? 'green';
    final names = env['SLICE_NAMES']!.split(',');
    final outDir = env['SLICE_OUT'] ?? 'build/sprites';
    final maxSide = int.parse(env['SLICE_SIZE'] ?? '256');
    final grid = int.parse(env['SLICE_GRID'] ?? '3');
    expect(names, hasLength(grid * grid));

    final img = await _decode(File(sheet!).readAsBytesSync());
    final w = img.width, h = img.height;
    final px = (await img.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!.buffer.asUint8List();

    // 1) 크로마 키 → 알파, 가장자리 색 번짐 제거.
    for (var i = 0; i < w * h; i++) {
      final o = i * 4;
      final r = px[o], g = px[o + 1], b = px[o + 2];
      final k = _keyness(r, g, b, key);
      px[o + 3] = ((1 - k) * 255).round();
      if (k > 0) {
        if (key == 'green') {
          px[o + 1] = math.min(g, math.max(r, b));
        } else {
          final cap = g + 30;
          px[o] = math.min(r, cap);
          px[o + 2] = math.min(b, cap);
        }
      }
    }
    // 1b) 칸 경계선 지우기 (생성기가 "선 없이"를 무시할 때).
    final erase = int.parse(env['SLICE_ERASE_GRID'] ?? '0');
    if (erase > 0) {
      for (var k = 1; k < grid; k++) {
        final bx = w * k ~/ grid, by = h * k ~/ grid;
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            if ((x - bx).abs() <= erase || (y - by).abs() <= erase) {
              px[(y * w + x) * 4 + 3] = 0;
            }
          }
        }
      }
    }
    // 2) 오른쪽 아래 생성기 표시 지우기.
    final mx = (w * 0.9).round(), my = (h * 0.9).round();
    for (var y = my; y < h; y++) {
      for (var x = mx; x < w; x++) {
        px[(y * w + x) * 4 + 3] = 0;
      }
    }

    // 3) 칸별로 가운데 그림과 이어진 영역만 남기고, 그 경계 상자로 자르고 줄인다.
    await Directory(outDir).create(recursive: true);
    final cw = w ~/ grid, ch = h ~/ grid;
    for (var cell = 0; cell < grid * grid; cell++) {
      final name = names[cell].trim();
      if (name == '-') continue;
      final cx = (cell % grid) * cw, cy = (cell ~/ grid) * ch;
      // 가운데에서 가장 가까운 불투명 점에서 시작하는 연결 영역 (알파 > 24).
      final inCell = Uint8List(cw * ch);
      int? seed;
      var best = double.infinity;
      for (var y = cy; y < cy + ch; y++) {
        for (var x = cx; x < cx + cw; x++) {
          if (px[(y * w + x) * 4 + 3] > 200) {
            final d =
                math.pow(x - cx - cw / 2, 2) + math.pow(y - cy - ch / 2, 2);
            if (d < best) {
              best = d.toDouble();
              seed = (y - cy) * cw + (x - cx);
            }
          }
        }
      }
      expect(seed, isNotNull, reason: '$name 칸이 비었다');
      // SLICE_ISOLATE=0 이면 칸 안의 모든 그림(물줄기·글자 같은 떨어진 조각 포함)을 남긴다.
      if (env['SLICE_ISOLATE'] == '0') {
        for (var i = 0; i < cw * ch; i++) {
          final x = cx + i % cw, y = cy + i ~/ cw;
          if (px[(y * w + x) * 4 + 3] > 24) inCell[i] = 1;
        }
      }
      final stack = <int>[seed!];
      inCell[seed] = 1;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        final lx = i % cw, ly = i ~/ cw;
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final nx = lx + dx, ny = ly + dy;
          if (nx < 0 || ny < 0 || nx >= cw || ny >= ch) continue;
          final ni = ny * cw + nx;
          if (inCell[ni] == 1) continue;
          if (px[((cy + ny) * w + cx + nx) * 4 + 3] > 24) {
            inCell[ni] = 1;
            stack.add(ni);
          }
        }
      }
      var x0 = cx + cw, y0 = cy + ch, x1 = cx, y1 = cy;
      for (var y = cy; y < cy + ch; y++) {
        for (var x = cx; x < cx + cw; x++) {
          if (inCell[(y - cy) * cw + (x - cx)] == 0) {
            px[(y * w + x) * 4 + 3] = 0; // 이어지지 않은 조각은 지운다
          } else {
            x0 = math.min(x0, x);
            y0 = math.min(y0, y);
            x1 = math.max(x1, x);
            y1 = math.max(y1, y);
          }
        }
      }
      expect(x1 > x0 && y1 > y0, isTrue, reason: '$name 칸이 비었다');
      final pad = (math.max(x1 - x0, y1 - y0) * 0.03).round();
      x0 = math.max(cx, x0 - pad);
      y0 = math.max(cy, y0 - pad);
      x1 = math.min(cx + cw - 1, x1 + pad);
      y1 = math.min(cy + ch - 1, y1 + pad);
      final bw = x1 - x0 + 1, bh = y1 - y0 + 1;
      final s = math.min(1.0, maxSide / math.max(bw, bh));
      final ow = math.max(1, (bw * s).round()),
          oh = math.max(1, (bh * s).round());
      final small = _downscale(px, w, x0, y0, bw, bh, ow, oh);
      final png = png8 ? _png8(small, ow, oh) : await _encode(small, ow, oh);
      File('$outDir/$name.png').writeAsBytesSync(png);
      // ignore: avoid_print
      print('$name: ${ow}x$oh (${png.length} bytes)');
    }
  }, skip: sheet == null);

  test('PNG 줄여 다시 쓰기', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final maxSide = int.parse(env['SLICE_SIZE'] ?? '256');
    final prefix = env['SLICE_PREFIX'] ?? '';
    final files = Directory(repack!).listSync().whereType<File>().where((f) {
      final name = f.uri.pathSegments.last;
      return name.endsWith('.png') && name.startsWith(prefix);
    }).toList()..sort((a, b) => a.path.compareTo(b.path));
    var before = 0, after = 0;
    for (final f in files) {
      final img = await _decode(f.readAsBytesSync());
      final px = (await img.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!.buffer.asUint8List();
      final s = math.min(1.0, maxSide / math.max(img.width, img.height));
      final ow = math.max(1, (img.width * s).round());
      final oh = math.max(1, (img.height * s).round());
      final small = s < 1
          ? _downscale(px, img.width, 0, 0, img.width, img.height, ow, oh)
          : px;
      final png = _png8(small, ow, oh);
      before += f.lengthSync();
      after += png.length;
      f.writeAsBytesSync(png);
    }
    // ignore: avoid_print
    print('${files.length}개: $before → $after bytes');
  }, skip: repack == null);
}
