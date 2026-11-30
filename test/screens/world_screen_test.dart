import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/app.dart';
import 'package:sudoku/controllers/sudoku_controller.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/screens/game_screen.dart';
import 'package:sudoku/screens/world_screen.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/city/city_gateway.dart';
import 'package:sudoku/services/city/city_service.dart';
import 'package:sudoku/services/city/city_store.dart';
import 'package:sudoku/services/purchase/purchase_service.dart';
import 'package:sudoku/services/purchase/retry_ticket_store.dart';
import 'package:sudoku/services/world/world_data.dart';
import 'package:sudoku/widgets/continue_card.dart';
import 'package:sudoku/widgets/number_pad.dart';
import 'package:sudoku/widgets/result_sheet.dart';
import 'package:sudoku/widgets/world/city_sheet.dart';
import 'package:sudoku/widgets/world/world_map.dart';
import 'package:sudoku/widgets/world_card.dart';

import '../fakes.dart';

/// 빈칸마다 그 행(행에 빈칸이 하나면)이나 열의 빠진 숫자를 넣어 푼다.
/// 변환된 퍼즐이라 정답 표는 모르지만 빈칸 3개뿐이라 이것으로 충분하다.
void solveSmall(SudokuController c) {
  final empty = [
    for (var i = 0; i < 81; i++)
      if (!c.isGiven(i) && c.valueAt(i) == 0) i,
  ];
  int missing(Iterable<int> cells) =>
      ({1, 2, 3, 4, 5, 6, 7, 8, 9}..removeAll(cells.map(c.valueAt))).first;
  for (final i in empty) {
    final r = i ~/ 9, col = i % 9;
    final row = [for (var k = 0; k < 9; k++) r * 9 + k];
    final column = [for (var k = 0; k < 9; k++) k * 9 + col];
    final rowEmpty = row.where((j) => c.valueAt(j) == 0).length;
    c
      ..select(i)
      ..input(missing(rowEmpty == 1 ? row : column));
  }
}

void main() {
  late WorldData world;
  late SharedPreferences prefs;
  late LocalCityGateway gw;
  late RetryTicketStore tickets;
  late CityService svc;
  late FakePurchase purchase;

  setUpAll(() {
    WorldMap.animate = false; // 구름·핀 애니메이션이 있으면 pumpAndSettle 이 끝나지 않는다.
    world = WorldData.parse(
      File('assets/world/cities.json').readAsStringSync(),
      File('assets/world/map.bin').readAsBytesSync(),
    );
  });

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(420, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    gw = LocalCityGateway(uid: 'me');
    tickets = RetryTicketStore(prefs);
    svc = CityService(CityStore(prefs), gw, tickets, nick: () => null);
    purchase = FakePurchase(
      const PurchaseLoading(),
      const PurchaseReady(r'$0.29', 'USD'),
    )..grantTo = tickets;
    await tester.pumpWidget(
      SudokuApp(
        deps: fakeDeps(
          prefs,
          city: svc,
          world: WorldRepository.fixed(world),
          withSaves: true,
          purchase: purchase,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> openSeoul(WidgetTester tester) async {
    await tester.tap(find.byType(WorldCard));
    await tester.pumpAndSettle();
    expect(find.byType(WorldScreen), findsOneWidget);
    unawaited(
      CitySheet.show(
        tester.element(find.byType(WorldScreen)),
        city: world.city('seoul-kr')!,
        service: svc,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CitySheet), findsOneWidget);
  }

  /// 시트의 버튼([label], 기본은 첫 "도전!" = 쉬움) → 안내 → 준비 화면 → 게임.
  Future<SudokuController> startEasy(
    WidgetTester tester, {
    String? label,
  }) async {
    await tester.tap(find.text(label ?? l10nEn.cityChallenge).first);
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.cityWarnTitle), findsOneWidget);
    expect(find.text(l10nEn.cityWarnNoPause), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, l10nEn.cityChallenge));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
    return Provider.of<SudokuController>(
      tester.element(find.byType(NumberPad)),
      listen: false,
    );
  }

  testWidgets('홈 카드 → 지도 → 검색 → 도시 시트 (1등 없음, 도전 4개)', (tester) async {
    await open(tester);
    expect(find.text(l10nEn.worldCardSub), findsOneWidget);
    await tester.tap(find.byType(WorldCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10nEn.worldSearchHint));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'seoul');
    await tester.pumpAndSettle();
    expect(find.text('South Korea'), findsOneWidget);
    await tester.tap(find.text('Seoul'));
    await tester.pumpAndSettle();

    expect(find.byType(CitySheet), findsOneWidget);
    expect(find.text('Seoul'), findsOneWidget);
    expect(find.text(l10nEn.cityChallenge), findsNWidgets(4));
    expect(find.text(l10nEn.weeklyNoLeader), findsNWidgets(4));
    expect(find.text(l10nEn.cityRule), findsOneWidget);
    expect(gw.championsCalls, 1);
  });

  testWidgets('1등 기록과 내가 1등인 난이도를 보여 준다', (tester) async {
    await open(tester);
    final easy = svc.board('seoul-kr', Difficulty.easy);
    gw.seed(
      easy.champDoc,
      Difficulty.hard,
      ChampEntry(uid: 'other', ms: 201234, nick: 'Kim', week: svc.week),
    );
    gw.seed(
      easy.champDoc,
      Difficulty.hell,
      ChampEntry(uid: 'me', ms: 501234, nick: '', week: svc.week),
    );
    await openSeoul(tester);
    expect(find.text('Kim'), findsOneWidget);
    expect(find.text('03:21.2'), findsOneWidget);
    expect(find.text(l10nEn.anonymous), findsOneWidget);
    expect(find.text(l10nEn.weeklyYouAreFirst), findsOneWidget);
    expect(find.text(l10nEn.nicknameSet), findsOneWidget);
    expect(find.text(l10nEn.cityPrevChamp), findsNothing);
  });

  testWidgets('이번 주 기록이 없으면 지난 1등을 "지난 1등"으로 보여 주고, 도전하면 바뀐다', (tester) async {
    await open(tester);
    final easy = svc.board('seoul-kr', Difficulty.easy);
    gw.seed(
      easy.champDoc,
      Difficulty.easy,
      ChampEntry(
        uid: 'other',
        ms: 31234,
        nick: 'Lee',
        week: previousCityWeekKey(svc.week),
      ),
    );
    await openSeoul(tester);
    expect(find.text('Lee'), findsOneWidget);
    expect(find.text('00:31.2'), findsOneWidget);
    expect(find.text(l10nEn.cityPrevChamp), findsOneWidget);
    expect(find.text(l10nEn.weeklyNoLeader), findsNWidgets(3));
    expect(find.text(l10nEn.cityChallenge), findsNWidgets(4), reason: '무료 도전');
  });

  testWidgets('도전: 안내 → 서버 시작 → 힌트 없는 게임, 나가면 확인 후 지도로', (tester) async {
    await open(tester);
    await openSeoul(tester);
    final c = await startEasy(tester);

    expect(c.challenge?.board.cityId, 'seoul-kr');
    expect(c.instantCheck, isTrue);
    expect(find.text(l10nEn.cityChip('Seoul')), findsOneWidget);
    expect(find.text(l10nEn.hint), findsNothing);
    expect(gw.starts, hasLength(1));
    expect(svc.needsTicket(svc.board('seoul-kr', Difficulty.easy)), isTrue);

    await tester.tap(find.byTooltip(l10nEn.more));
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.restartSame), findsNothing);
    expect(find.text(l10nEn.instantCheck), findsNothing);
    expect(find.text(l10nEn.soundEffects), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10nEn.back));
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.cityLeaveTitle), findsOneWidget);
    await tester.tap(find.text(l10nEn.cityLeave));
    await tester.pumpAndSettle();
    expect(find.byType(WorldScreen), findsOneWidget);

    // 홈의 이어하기 카드에 도시가 보인다.
    Navigator.of(tester.element(find.byType(WorldScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ContinueCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ContinueCard),
        matching: find.text('Seoul'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox()); // 게임 타이머 정리
  });

  testWidgets('클리어: 너무 빠른 기록은 등록되지 않고, "다른 도시 도전" 은 지도로', (tester) async {
    await open(tester);
    await openSeoul(tester);
    final c = await startEasy(tester);
    solveSmall(c);
    await tester.pumpAndSettle();

    expect(find.byType(ResultSheet), findsOneWidget);
    expect(find.text(l10nEn.cityRejected), findsOneWidget);
    expect(find.text(l10nEn.continueWithAd), findsNothing);
    expect(find.text(l10nEn.restartSame), findsNothing);
    expect(gw.claimCalls, 0);
    await tester.tap(find.text(l10nEn.cityBackToMap));
    await tester.pumpAndSettle();
    expect(find.byType(WorldScreen), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
  });

  testWidgets('무료 도전을 쓴 뒤: 재도전 가격 → 구매 → 재도전권 사용', (tester) async {
    await open(tester);
    final easy = svc.board('seoul-kr', Difficulty.easy);
    await svc.store.markStarted(easy.id);
    await svc.store.markFailed(easy.id);
    await openSeoul(tester);

    expect(find.text(l10nEn.cityMyFailed), findsOneWidget);
    final buy = find.text(l10nEn.cityRetryPrice(r'$0.29'));
    expect(buy, findsOneWidget);
    await tester.tap(buy);
    await tester.pumpAndSettle();
    expect(purchase.buyRetryCalls, 1);
    expect(tickets.tickets.value, 1);
    expect(find.text(l10nEn.cityUseTicket), findsOneWidget);
    expect(find.text(l10nEn.cityTickets(1)), findsOneWidget);

    final c = await startEasy(tester, label: l10nEn.cityUseTicket);
    expect(c.challenge?.board.difficulty, Difficulty.easy);
    expect(c.challenge?.attempt, 0, reason: '서버 시도 번호는 이 기기에서 처음');
    expect(tickets.tickets.value, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('오프라인이면 시작하지 않고 안내한다 (무료 도전 유지)', (tester) async {
    await open(tester);
    await openSeoul(tester);
    gw.offline = true;
    await tester.tap(find.text(l10nEn.cityChallenge).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10nEn.cityChallenge));
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.cityOnlineRequired), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
    expect(svc.needsTicket(svc.board('seoul-kr', Difficulty.easy)), isFalse);
  });
}
