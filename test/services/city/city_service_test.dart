import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/city/city_gateway.dart';
import 'package:sudoku/services/city/city_service.dart';
import 'package:sudoku/services/city/city_store.dart';
import 'package:sudoku/services/purchase/retry_ticket_store.dart';
import 'package:sudoku/services/weekly/leaderboard_gateway.dart';

/// 제출이 실패할 때마다 서버 시계를 [step] 만큼 앞당긴다 (재시도 마감 시험용).
class _SlowGateway extends LocalCityGateway {
  _SlowGateway(this.advance, {super.now}) : super(uid: 'me');

  final void Function() advance;

  @override
  Future<LbResult<ClaimResult>> claim(
    String champDoc,
    Difficulty d, {
    required String uid,
    required int ms,
    required String nick,
    required int attempt,
    required String week,
  }) {
    advance();
    return super.claim(
      champDoc,
      d,
      uid: uid,
      ms: ms,
      nick: nick,
      attempt: attempt,
      week: week,
    );
  }
}

Future<CitySubmitState> _settled(ValueListenable<CitySubmitState> s) async {
  for (var i = 0; i < 200 && s.value is CitySending; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return s.value;
}

void main() {
  late DateTime t;
  late SharedPreferences prefs;
  late LocalCityGateway gw;
  late RetryTicketStore tickets;
  late CityService svc;
  String? nick;

  CityService make(CityGateway g) => CityService(
    CityStore(prefs, now: () => t),
    g,
    tickets,
    nick: () => nick,
    now: () => t,
    retryDelay: Duration.zero,
  );

  setUp(() async {
    t = DateTime.utc(2026, 12, 10, 3); // 주 2971 (12/7 월 ~ 12/13 일)
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    gw = LocalCityGateway(uid: 'me', now: () => t);
    tickets = RetryTicketStore(prefs);
    nick = 'Alpha';
    svc = make(gw);
  });

  CityBoard hard() => svc.board('seoul-kr', Difficulty.hard);

  group('시작', () {
    test('첫 도전은 무료, 그다음은 재도전권 1장', () async {
      final b = hard();
      expect(svc.needsTicket(b), isFalse);
      final ch = await svc.begin(b);
      expect(ch?.attempt, 0);
      expect(ch?.startedAt, t);
      expect(svc.needsTicket(b), isTrue);
      expect(gw.starts.keys, ['me/${b.attemptId(0)}']);

      expect(await svc.begin(b), isNull, reason: '재도전권 없음');
      expect(gw.beginCalls, 1, reason: '서버에 묻지도 않는다');

      await tickets.grant('tx1');
      final ch2 = await svc.begin(b);
      expect(ch2?.attempt, 1);
      expect(tickets.tickets.value, 0);
    });

    test('오프라인이면 시작하지 않고 무료 도전·재도전권을 쓰지 않는다', () async {
      gw.offline = true;
      expect(await svc.preflight(), isFalse);
      expect(await svc.begin(hard()), isNull);
      expect(svc.needsTicket(hard()), isFalse);

      gw.offline = false;
      await svc.begin(hard());
      await tickets.grant('tx1');
      gw.offline = true;
      expect(await svc.begin(hard()), isNull);
      expect(tickets.tickets.value, 1, reason: '서버가 받지 않으면 재도전권을 쓰지 않는다');
    });

    test('같은 시도 번호를 다시 쓰지 않는다 (실패한 시작도 번호를 쓴다)', () async {
      await svc.preflight();
      gw.offline = true;
      await svc.begin(hard());
      gw.offline = false;
      final ch = await svc.begin(hard());
      expect(ch?.attempt, 1);
    });
  });

  group('클리어 제출', () {
    test('1등이 없으면 내가 1등', () async {
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 3));
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CityChampion>());
      expect((s as CityChampion).needsNick, isFalse);
      expect(svc.store.isMine('seoul-kr', Difficulty.hard), isTrue);
      expect(svc.store.stateOf(ch.board.id).bestMs, 180000);
      final e = gw.docs[ch.board.champDoc]![Difficulty.hard]!;
      expect((e.uid, e.ms, e.nick, e.week), ('me', 180000, 'Alpha', '2971'));
    });

    test('닉네임이 없으면 1등 후 닉네임을 묻는다', () async {
      nick = null;
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 3));
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CityChampion>());
      expect((s as CityChampion).needsNick, isTrue);
    });

    test('이번 주에 더 빠른 1등이 있으면 그 기록을 보여 준다', () async {
      final b = hard();
      gw.seed(
        b.champDoc,
        Difficulty.hard,
        const ChampEntry(uid: 'other', ms: 100000, nick: 'Fast', week: '2971'),
      );
      final ch = (await svc.begin(b))!;
      t = t.add(const Duration(minutes: 3));
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CityNotChampion>());
      expect((s as CityNotChampion).champion.nick, 'Fast');
      expect(svc.store.isMine('seoul-kr', Difficulty.hard), isFalse);
    });

    test('매주 초기화: 지난주 1등은 더 빨라도 이번 주 첫 기록이 1등이 된다', () async {
      final b = hard();
      gw.seed(
        b.champDoc,
        Difficulty.hard,
        const ChampEntry(uid: 'other', ms: 61000, nick: 'Old', week: '2970'),
      );
      final ch = (await svc.begin(b))!;
      t = t.add(const Duration(minutes: 3));
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CityChampion>());
      final e = gw.docs[b.champDoc]![Difficulty.hard]!;
      expect((e.uid, e.ms, e.week), ('me', 180000, '2971'));
      expect(svc.cachedChampions('seoul-kr'), isNull, reason: '조회 전에는 캐시 없음');
    });

    test('주 경계를 넘긴 도전은 등록되지 않는다 (서버 규칙과 같음)', () async {
      t = DateTime.utc(2026, 12, 13, 23, 58); // 일요일 23:58 UTC = 월요일 08:58 KST
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 3)); // 다음 주
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CityRejected>());
      expect(gw.docs, isEmpty);
    });

    test('서버가 잰 시간보다 30초 넘게 짧은 기록은 거부 (일시정지·캡처 풀이)', () async {
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 10));
      final s = await _settled(svc.onCleared(ch, 120000));
      expect(s, isA<CityRejected>());
      expect(gw.docs, isEmpty);
    });

    test('사람이 낼 수 없는 기록은 보내지 않고 거부', () async {
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(seconds: 20));
      final s = await _settled(svc.onCleared(ch, 20000));
      expect(s, isA<CityRejected>());
      expect(gw.claimCalls, 0);
    });

    test('연결이 안 되면 제출 마감까지만 다시 보내고 실패를 알린다', () async {
      final slow = _SlowGateway(
        () => t = t.add(const Duration(seconds: 5)),
        now: () => t,
      );
      svc = make(slow);
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 3));
      slow.offline = true;
      final s = await _settled(svc.onCleared(ch, 180000));
      expect(s, isA<CitySendFailed>());
      // 20초 마감 / 5초 간격 → 4~5회
      expect(slow.claimCalls, inInclusiveRange(4, 5));
    });

    test('잠깐 끊겼다 이어지면 다시 보내서 등록한다', () async {
      var calls = 0;
      final flaky = _SlowGateway(() {
        calls++;
        t = t.add(const Duration(seconds: 2));
      }, now: () => t);
      svc = make(flaky);
      final ch = (await svc.begin(hard()))!;
      t = t.add(const Duration(minutes: 3));
      flaky.offline = true;
      final out = svc.onCleared(ch, 180000);
      while (calls < 2) {
        await Future<void>.delayed(Duration.zero);
      }
      flaky.offline = false;
      expect(await _settled(out), isA<CityChampion>());
    });
  });

  group('1등 조회', () {
    test('60초 동안은 캐시, force 면 다시 읽는다', () async {
      await svc.champions('seoul-kr');
      await svc.champions('seoul-kr');
      expect(gw.championsCalls, 1);
      t = t.add(const Duration(seconds: 61));
      await svc.champions('seoul-kr');
      expect(gw.championsCalls, 2);
      await svc.champions('seoul-kr', force: true);
      expect(gw.championsCalls, 3);
    });

    test('조회 결과로 내 1등 표시를 맞춘다 (지난 1등 포함)', () async {
      final b = hard();
      await svc.store.setMine('seoul-kr', Difficulty.hard, true);
      gw.seed(
        b.champDoc,
        Difficulty.hard,
        const ChampEntry(uid: 'other', ms: 90000, nick: '', week: '2971'),
      );
      gw.seed(
        b.champDoc,
        Difficulty.easy,
        const ChampEntry(uid: 'me', ms: 60000, nick: 'Alpha', week: '2968'),
      );
      final r = await svc.champions('seoul-kr');
      expect(r, isA<LbOk<Champions>>());
      await Future<void>.delayed(Duration.zero);
      expect(svc.store.isMine('seoul-kr', Difficulty.hard), isFalse);
      expect(svc.store.isMine('seoul-kr', Difficulty.easy), isTrue);
    });

    test('이번 주 기록이 없으면 지난 1등을 그대로 돌려준다', () async {
      final b = hard();
      gw.seed(
        b.champDoc,
        Difficulty.hard,
        const ChampEntry(uid: 'other', ms: 90000, nick: 'Kim', week: '2969'),
      );
      final r = await svc.champions('seoul-kr');
      final e = (r as LbOk<Champions>).value[Difficulty.hard]!;
      expect(e.nick, 'Kim');
      expect(e.isPrevious(svc.week), isTrue);
      expect(svc.cachedChampions('seoul-kr')?[Difficulty.hard]?.nick, 'Kim');
    });
  });

  test('닉네임을 바꾸면 내가 1등인 기록(지난 1등 포함)에 반영한다', () async {
    final ch = (await svc.begin(hard()))!;
    t = t.add(const Duration(minutes: 3));
    await _settled(svc.onCleared(ch, 180000));
    final tokyo = CityBoard.champDocOf('tokyo-jp');
    gw.seed(
      tokyo,
      Difficulty.easy,
      const ChampEntry(uid: 'me', ms: 50000, nick: 'Alpha', week: '2965'),
    );
    await svc.store.setMine('tokyo-jp', Difficulty.easy, true);
    await svc.syncNick('Beta');
    expect(gw.docs[ch.board.champDoc]![Difficulty.hard]!.nick, 'Beta');
    final old = gw.docs[tokyo]![Difficulty.easy]!;
    expect((old.nick, old.week), ('Beta', '2965'), reason: '주는 그대로');
    expect(gw.updateNickCalls, 2);
  });

  test('실패는 기록하고 서버에는 보내지 않는다', () async {
    final ch = (await svc.begin(hard()))!;
    svc.onFailed(ch);
    await Future<void>.delayed(Duration.zero);
    expect(svc.store.stateOf(ch.board.id).play, CityPlay.failed);
    expect(gw.claimCalls, 0);
  });

  test('주가 바뀌면 새 보드 (무료 도전이 다시 생긴다)', () async {
    await svc.begin(hard());
    expect(svc.needsTicket(hard()), isTrue);
    t = DateTime.utc(2026, 12, 14, 0, 0, 1); // 다음 월요일 (KST 09:00)
    expect(svc.week, '2972');
    expect(svc.needsTicket(hard()), isFalse);
    expect(
      hard().champDoc,
      CityBoard.champDocOf('seoul-kr'),
      reason: '1등 문서는 그대로',
    );
  });
}
