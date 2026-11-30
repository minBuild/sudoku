// 세계 지도 미리보기 PNG. 평소에는 skip 되고 다음으로 실행한다:
//   $env:RENDER_WORLD='C:\temp\world'; flutter test test/tool/render_world_test.dart; Remove-Item Env:RENDER_WORLD
// 출력: <RENDER_WORLD>/world_*.png (글자는 테스트 폰트라 네모로 보인다. 배치만 확인).
@Tags(['tool'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/services/world/map_art.dart';
import 'package:sudoku/services/world/world_data.dart';
import 'package:sudoku/widgets/world/world_map.dart';

void main() {
  final out = Platform.environment['RENDER_WORLD'];

  testWidgets('세계 지도 PNG 렌더', (tester) async {
    final data = WorldData.parse(
      File('assets/world/cities.json').readAsStringSync(),
      File('assets/world/map.bin').readAsBytesSync(),
    );
    final key = GlobalKey();
    final focus = WorldMapController();
    WorldMap.animate = false;
    // 지도 그림을 파일에서 디코딩해 넣는다.
    final art = <String, ui.Image>{};
    await tester.runAsync(() async {
      for (final s in [...MapArt.sprites, ...MapArt.landmarks.values]) {
        final codec = await ui.instantiateImageCodec(
          File(MapArt.asset(s)).readAsBytesSync(),
        );
        art[s] = (await codec.getNextFrame()).image;
      }
    });
    MapArt.debugSet(art);

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await tester.runAsync(() => boundary.toImage());
      final png = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.png),
      );
      final f = File('$out/world_$name.png');
      await tester.runAsync(() async {
        await f.parent.create(recursive: true);
        await f.writeAsBytes(png!.buffer.asUint8List());
      });
    }

    tester.view
      ..physicalSize = const Size(390, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final seoul = data.city('seoul-kr')!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: WorldMap(
              data: data,
              lang: 'ko',
              initial: seoul,
              controller: focus,
              selected: 'busan-kr',
              champ: const {'seoul-kr', 'shanghai-cn'},
              played: const {'osaka-jp', 'busan-kr', 'taipei-tw'},
              onCityTap: (_) {},
            ),
          ),
        ),
      ),
    );
    await shot('seoul');
    focus.focus(data.city('paris-fr')!, scale: 1);
    await shot('paris_1x');
    focus.focus(data.city('paris-fr')!, scale: 4);
    await shot('paris_4x');
    focus.focus(data.city('cairo-eg')!, scale: 1);
    await shot('atlantic_1x');
    focus.focus(data.city('london-gb')!, scale: 3);
    await shot('london_3x');
    focus.focus(data.city('berlin-de')!, scale: 2);
    await shot('europe_2x');
    focus.focus(data.city('osaka-jp')!, scale: 3);
    await shot('japan_3x');
    focus.focus(data.city('mexico-city-mx')!, scale: 1);
    await shot('americas_1x');
    focus.focus(data.city('bangkok-th')!, scale: 1);
    await shot('asia_1x');
  }, skip: out == null);
}
