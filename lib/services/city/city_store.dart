import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/difficulty.dart';
import 'city_board.dart';

/// 보드 1개의 내 상태.
enum CityPlay { none, playing, solved, failed }

@immutable
class CityBoardState {
  const CityBoardState({
    this.next = 0,
    this.used = false,
    this.bestMs,
    this.play = CityPlay.none,
  });

  /// 다음 서버 시작 기록 번호. 시작을 시도할 때마다 올라간다(실패해도).
  final int next;

  /// 무료 첫 도전을 썼다. 이후 도전은 재도전권이 필요하다.
  final bool used;

  /// 클리어한 기록 중 가장 빠른 것.
  final int? bestMs;

  /// 마지막 도전의 상태.
  final CityPlay play;

  CityBoardState copyWith({
    int? next,
    bool? used,
    int? bestMs,
    CityPlay? play,
  }) => CityBoardState(
    next: next ?? this.next,
    used: used ?? this.used,
    bestMs: bestMs ?? this.bestMs,
    play: play ?? this.play,
  );

  Map<String, Object?> toJson() => {
    'n': next,
    if (used) 'u': 1,
    'b': ?bestMs,
    'p': play.name,
  };

  static CityBoardState fromJson(Object? j) {
    if (j is! Map) return const CityBoardState();
    final n = j['n'], b = j['b'];
    return CityBoardState(
      next: n is int && n >= 0 ? n : 0,
      used: j['u'] == 1,
      bestMs: b is int ? b : null,
      play: CityPlay.values.asNameMap()[j['p']] ?? CityPlay.none,
    );
  }
}

/// 도시 도전 로컬 상태: 보드별 시도·결과(이번 주와 지난주만 보관), 내가 1등인 도시·난이도.
class CityStore {
  CityStore(this._prefs, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _boardsKey = 'city_boards_v1';

  /// v2: 주와 상관없는 `도시_난이도` (v1 은 달별 보드 ID 였다).
  static const _mineKey = 'city_mine_v2';

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  /// 상태가 바뀔 때마다 올라간다. 지도·홈 카드가 듣는다.
  final ValueNotifier<int> changes = ValueNotifier(0);

  CityBoardState stateOf(String boardId) =>
      CityBoardState.fromJson(_boards()[boardId]);

  /// 서버 시작 기록 번호를 하나 예약한다. 같은 번호를 두 번 쓰지 않도록 먼저 저장한다.
  Future<int> reserveAttempt(String boardId) async {
    final s = stateOf(boardId);
    await _put(boardId, s.copyWith(next: s.next + 1));
    return s.next;
  }

  Future<void> markStarted(String boardId) async {
    await _put(
      boardId,
      stateOf(boardId).copyWith(used: true, play: CityPlay.playing),
    );
    changes.value++;
  }

  Future<void> markSolved(String boardId, int ms) async {
    final s = stateOf(boardId);
    final best = s.bestMs == null || ms < s.bestMs! ? ms : s.bestMs;
    await _put(boardId, s.copyWith(bestMs: best, play: CityPlay.solved));
    changes.value++;
  }

  Future<void> markFailed(String boardId) async {
    await _put(boardId, stateOf(boardId).copyWith(play: CityPlay.failed));
    changes.value++;
  }

  /// 그 주에 무료 도전을 쓴(도전한) 도시 ID.
  Set<String> playedCities(String week) => {
    for (final e in _boards().entries)
      if (CityBoard.parse(e.key) case final b?
          when b.week == week && CityBoardState.fromJson(e.value).used)
        b.cityId,
  };

  // -------------------- 내가 1등인 도시·난이도 --------------------
  // 서버의 1등은 새 기록이 나올 때까지 남으므로(지난 1등) 주와 상관없이 둔다.
  // 1등 조회·제출 결과로 맞춘다.

  static String mineId(String cityId, Difficulty d) => '${cityId}_${d.name}';

  static (String, Difficulty)? _parseMine(String id) {
    final i = id.lastIndexOf('_');
    if (i <= 0) return null;
    final d = Difficulty.values.asNameMap()[id.substring(i + 1)];
    return d == null ? null : (id.substring(0, i), d);
  }

  Set<String> get mine => _readList(_mineKey).toSet();

  bool isMine(String cityId, Difficulty d) => mine.contains(mineId(cityId, d));

  /// 내가 1등인 (도시, 난이도).
  Iterable<(String, Difficulty)> get mineEntries =>
      mine.map(_parseMine).nonNulls;

  /// 난이도 하나라도 내가 1등인 도시 ID.
  Set<String> get mineCities => {for (final (c, _) in mineEntries) c};

  Future<void> setMine(String cityId, Difficulty d, bool isMine) async {
    final s = mine;
    final id = mineId(cityId, d);
    final changed = isMine ? s.add(id) : s.remove(id);
    if (!changed) return;
    await _safe(_prefs.setString(_mineKey, jsonEncode(s.toList())));
    changes.value++;
  }

  // -------------------- 내부 --------------------

  bool _keep(String? week) {
    if (week == null) return false;
    final now = cityWeekKey(_now());
    return week == now || week == previousCityWeekKey(now);
  }

  /// 이 키는 이 클래스만 쓰므로 읽은 값을 기억해 둔다 (지도가 자주 읽는다).
  Map<String, Object?>? _boardsCache;

  Map<String, Object?> _boards() => _boardsCache ??= _readBoards();

  Map<String, Object?> _readBoards() {
    try {
      final raw = _prefs.getString(_boardsKey);
      if (raw == null) return {};
      final m = jsonDecode(raw);
      return m is Map<String, dynamic> ? m : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _put(String boardId, CityBoardState s) {
    final m = Map.of(_boards())..[boardId] = s.toJson();
    m.removeWhere((id, _) => !_keep(CityBoard.parse(id)?.week));
    _boardsCache = m;
    return _safe(_prefs.setString(_boardsKey, jsonEncode(m)));
  }

  List<String> _readList(String key) {
    try {
      final raw = _prefs.getString(key);
      if (raw == null) return [];
      return (jsonDecode(raw) as List).whereType<String>().toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _safe(Future<bool> f) async {
    try {
      await f;
    } catch (e) {
      debugPrint('CityStore: 저장 실패 ($e)');
    }
  }
}
