import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/city/city_store.dart';

void main() {
  late SharedPreferences prefs;
  // 2026-12-10(목) = 주 2971.
  var now = DateTime.utc(2026, 12, 10);
  CityStore store() => CityStore(prefs, now: () => now);

  setUp(() async {
    now = DateTime.utc(2026, 12, 10);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  const b = CityBoard('2971', 'seoul-kr', Difficulty.hard);

  test('시도 번호는 예약할 때마다 올라가고 저장된다', () async {
    final s = store();
    expect(await s.reserveAttempt(b.id), 0);
    expect(await s.reserveAttempt(b.id), 1);
    expect(store().stateOf(b.id).next, 2, reason: '새로 읽어도 같다');
    expect(store().stateOf(b.id).used, isFalse, reason: '시작 전에는 무료 도전이 남는다');
  });

  test('시작 → 클리어: 무료 도전을 쓰고 가장 빠른 기록을 남긴다', () async {
    final s = store();
    await s.markStarted(b.id);
    expect(s.stateOf(b.id).play, CityPlay.playing);
    await s.markSolved(b.id, 200000);
    await s.markSolved(b.id, 250000);
    final st = store().stateOf(b.id);
    expect(st.used, isTrue);
    expect(st.bestMs, 200000);
    expect(st.play, CityPlay.solved);
    expect(s.playedCities('2971'), {'seoul-kr'});
    expect(s.playedCities('2970'), isEmpty);
  });

  test('실패는 기록을 지우지 않는다', () async {
    final s = store();
    await s.markStarted(b.id);
    await s.markSolved(b.id, 200000);
    await s.markFailed(b.id);
    expect(s.stateOf(b.id).bestMs, 200000);
    expect(s.stateOf(b.id).play, CityPlay.failed);
  });

  test('내가 1등인 도시·난이도: 추가·제거, 주가 바뀌어도 남는다', () async {
    final s = store();
    var changes = 0;
    s.changes.addListener(() => changes++);
    await s.setMine('seoul-kr', Difficulty.hard, true);
    await s.setMine('seoul-kr', Difficulty.hard, true); // 그대로면 알리지 않는다
    await s.setMine('rio-de-janeiro-br', Difficulty.easy, true);
    expect(s.isMine('seoul-kr', Difficulty.hard), isTrue);
    expect(s.isMine('seoul-kr', Difficulty.easy), isFalse);
    expect(s.mineCities, {'seoul-kr', 'rio-de-janeiro-br'});
    expect(s.mineEntries, contains(('rio-de-janeiro-br', Difficulty.easy)));

    now = DateTime.utc(2027, 2, 1); // 몇 주 뒤
    expect(store().isMine('seoul-kr', Difficulty.hard), isTrue);

    await s.setMine('seoul-kr', Difficulty.hard, false);
    expect(s.isMine('seoul-kr', Difficulty.hard), isFalse);
    expect(s.mineCities, {'rio-de-janeiro-br'});
    expect(changes, 3);
  });

  test('보드 상태는 이번 주와 지난주만 보관한다', () async {
    final s = store();
    const old = CityBoard('2969', 'seoul-kr', Difficulty.easy);
    const last = CityBoard('2970', 'seoul-kr', Difficulty.easy);
    await s.markStarted(old.id);
    await s.markStarted(last.id);
    await s.markStarted(b.id);
    expect(store().stateOf(old.id).used, isFalse);
    expect(store().stateOf(last.id).used, isTrue);
    expect(store().stateOf(b.id).used, isTrue);
  });

  test('깨진 저장값은 빈 상태로 읽는다', () async {
    SharedPreferences.setMockInitialValues({
      'city_boards_v1': '{not json',
      'city_mine_v2': '[1, 2, "seoul-kr_expert_x", "_hard"]',
    });
    prefs = await SharedPreferences.getInstance();
    final s = store();
    expect(s.stateOf(b.id).next, 0);
    expect(s.mineEntries, isEmpty);
    expect(s.mineCities, isEmpty);
  });

  test('예전 달 키 저장값은 무시한다', () async {
    SharedPreferences.setMockInitialValues({
      'city_boards_v1': '{"2026-12_seoul-kr_hard_g1": {"n": 1, "u": 1}}',
      'city_mine_v1': '["2026-12_seoul-kr_hard_g1"]',
    });
    prefs = await SharedPreferences.getInstance();
    final s = store();
    expect(s.playedCities('2971'), isEmpty);
    expect(s.mineCities, isEmpty);
    expect(s.stateOf(b.id).used, isFalse);
  });
}
