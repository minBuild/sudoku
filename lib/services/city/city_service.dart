import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/difficulty.dart';
import '../purchase/retry_ticket_store.dart';
import '../weekly/leaderboard_gateway.dart';
import 'city_board.dart';
import 'city_gateway.dart';
import 'city_store.dart';

/// 결과 시트의 도시 도전 줄.
sealed class CitySubmitState {
  const CitySubmitState();
}

final class CitySending extends CitySubmitState {
  const CitySending();
}

/// 이 도시·난이도의 이번 주 1등이 됐다.
final class CityChampion extends CitySubmitState {
  const CityChampion(this.ms, {required this.needsNick});
  final int ms;
  final bool needsNick;
}

/// 이번 주 1등이 더 빠르다.
final class CityNotChampion extends CitySubmitState {
  const CityNotChampion(this.champion);
  final ChampEntry champion;
}

/// 서버가 기록을 받지 않았다 (시간이 맞지 않음, 사람이 낼 수 없는 기록).
final class CityRejected extends CitySubmitState {
  const CityRejected();
}

/// 연결이 끊겨 제출 시간 안에 보내지 못했다.
final class CitySendFailed extends CitySubmitState {
  const CitySendFailed();
}

/// 도시 도전. 게임 경로에서는 await 하지 않는다. BuildContext 없음.
class CityService {
  CityService(
    this.store,
    this._gw,
    this.tickets, {
    required String? Function() nick,
    DateTime Function()? now,
    this.retryDelay = const Duration(seconds: 2),
  }) : _nick = nick,
       _now = now ?? DateTime.now;

  static const champsTtl = Duration(seconds: 60);

  final CityStore store;
  final CityGateway _gw;
  final RetryTicketStore tickets;
  final String? Function() _nick;
  final DateTime Function() _now;

  /// 제출 실패 뒤 다시 보내기까지 기다리는 시간.
  final Duration retryDelay;

  String? _uid;
  final _champs = <String, (DateTime, Champions)>{};

  /// 마지막으로 확인한 내 익명 uid.
  String? get uid => _uid;

  DateTime get now => _now();

  /// 이번 주 키 ([cityWeekKey]). 월요일 00:00 UTC 에 바뀐다.
  String get week => cityWeekKey(_now());

  CityBoard board(String cityId, Difficulty d) => CityBoard(week, cityId, d);

  /// 무료 첫 도전을 이미 썼으면 재도전권이 필요하다.
  bool needsTicket(CityBoard b) => store.stateOf(b.id).used;

  Future<String?> _ensureUid() async {
    final u = await _gw.ensureUser();
    if (u is LbOk<String>) return _uid = u.value;
    return null;
  }

  /// 캐시에 있는 1등 (없으면 null). 화면이 먼저 그릴 때 쓴다.
  Champions? cachedChampions(String cityId) =>
      _champs[CityBoard.champDocOf(cityId)]?.$2;

  /// 그 도시의 가장 최근 1등들 (이번 주 기록이 없으면 지난 1등). [champsTtl] 동안은 다시 읽지 않는다.
  Future<LbResult<Champions>> champions(
    String cityId, {
    bool force = false,
  }) async {
    final doc = CityBoard.champDocOf(cityId);
    final hit = _champs[doc];
    final at = hit?.$1;
    if (!force &&
        at != null &&
        _now().difference(at) < champsTtl &&
        !_now().isBefore(at)) {
      return LbOk(hit!.$2);
    }
    await _ensureUid();
    final r = await _gw.champions(doc);
    if (r is LbOk<Champions>) _remember(cityId, r.value);
    return r;
  }

  void _remember(String cityId, Champions c) {
    _champs[CityBoard.champDocOf(cityId)] = (_now(), c);
    final me = _uid;
    if (me == null) return;
    for (final d in cityDifficulties) {
      unawaited(store.setMine(cityId, d, c[d]?.uid == me));
    }
  }

  /// 광고·퍼즐 생성 전에 연결을 확인한다. 오프라인이면 도전을 시작하지 않는다.
  Future<bool> preflight() async => await _ensureUid() != null;

  /// 서버에 시작을 기록한다. 성공해야 판을 시작한다.
  /// 재도전이면 서버가 시작을 받은 뒤에 재도전권 1장을 쓴다.
  Future<CityChallenge?> begin(CityBoard b) async {
    final retry = needsTicket(b);
    if (retry && tickets.tickets.value <= 0) return null;
    final uid = _uid ?? await _ensureUid();
    if (uid == null) return null;
    final att = await store.reserveAttempt(b.id);
    final r = await _gw.begin(
      uid,
      b.attemptId(att),
      expireAt: cityWeekEndUtc(b.week).add(const Duration(days: 7)),
    );
    if (r is! LbOk) return null;
    if (retry && !await tickets.consume()) return null;
    await store.markStarted(b.id);
    return CityChallenge(board: b, attempt: att, startedAt: _now());
  }

  void onFailed(CityChallenge ch) => unawaited(store.markFailed(ch.board.id));

  /// 클리어 직후. 결과 시트가 바로 그릴 수 있게 상태를 돌려주고 제출은 뒤에서 한다.
  ValueListenable<CitySubmitState> onCleared(CityChallenge ch, int ms) {
    unawaited(store.markSolved(ch.board.id, ms));
    if (!CityPolicy.validMs(ch.board.difficulty, ms)) {
      return ValueNotifier(const CityRejected());
    }
    final out = ValueNotifier<CitySubmitState>(const CitySending());
    unawaited(_submit(ch, ms, out));
    return out;
  }

  /// 규칙이 시작부터 잰 시간을 보므로 늦게 보내면 거부된다. [CityPolicy.submitWindow] 안에서만 다시 보낸다.
  Future<void> _submit(
    CityChallenge ch,
    int ms,
    ValueNotifier<CitySubmitState> out,
  ) async {
    final b = ch.board;
    final deadline = _now().add(CityPolicy.submitWindow);
    while (true) {
      final uid = _uid ?? await _ensureUid();
      final r = uid == null
          ? const LbFail<ClaimResult>()
          : await _gw.claim(
              b.champDoc,
              b.difficulty,
              uid: uid,
              ms: ms,
              nick: _nick() ?? '',
              attempt: ch.attempt,
              week: b.week,
            );
      switch (r) {
        case LbOk(value: Claimed()):
          await store.setMine(b.cityId, b.difficulty, true);
          _patchCache(
            b,
            ChampEntry(uid: uid!, ms: ms, nick: _nick() ?? '', week: b.week),
          );
          out.value = CityChampion(ms, needsNick: _nick() == null);
          return;
        case LbOk(value: NotFaster(:final champion)):
          await store.setMine(b.cityId, b.difficulty, champion.uid == uid);
          _patchCache(b, champion);
          out.value = CityNotChampion(champion);
          return;
        case LbOk(value: ClaimRejected()):
          out.value = const CityRejected();
          return;
        case LbFail():
          if (!_now().isBefore(deadline)) {
            out.value = const CitySendFailed();
            return;
          }
          await Future<void>.delayed(retryDelay);
      }
    }
  }

  void _patchCache(CityBoard b, ChampEntry e) {
    final hit = _champs[b.champDoc];
    if (hit == null) return;
    _champs[b.champDoc] = (hit.$1, {...hit.$2, b.difficulty: e});
  }

  /// 닉네임이 바뀌면 내가 1등인 기록(지난 1등 포함)에 반영한다. 실패는 무시한다.
  Future<void> syncNick(String nick) async {
    final mine = store.mineEntries.toList();
    if (mine.isEmpty) return;
    final uid = _uid ?? await _ensureUid();
    if (uid == null) return;
    for (final (cityId, d) in mine) {
      await _gw.updateNick(
        CityBoard.champDocOf(cityId),
        d,
        uid: uid,
        nick: nick,
      );
    }
    _champs.clear();
  }
}
