import 'package:flutter/foundation.dart';

import '../../models/difficulty.dart';
import '../weekly/leaderboard_gateway.dart';
import 'city_board.dart';

/// 도시·난이도의 가장 최근 1등. 매주 초기화하지만, 이번 주 기록이 나오기 전까지는
/// 지난 1등([week] 이 이번 주가 아님)을 그대로 보여 준다.
@immutable
class ChampEntry {
  const ChampEntry({
    required this.uid,
    required this.ms,
    required this.nick,
    required this.week,
  });

  final String uid;
  final int ms;

  /// 서버 값. '' 이면 화면에는 "익명".
  final String nick;

  /// 기록을 세운 주 ([cityWeekKey]). 서버 필드 `wk`.
  final String week;

  /// [currentWeek] 이전에 세운 기록이다 (화면에 "지난 1등").
  bool isPrevious(String currentWeek) => week != currentWeek;
}

/// 도시 1개의 1등들 (난이도 → 가장 최근 1등). 1등이 한 번도 없었던 난이도는 빠진다.
typedef Champions = Map<Difficulty, ChampEntry>;

sealed class ClaimResult {
  const ClaimResult();
}

/// 내가 1등이 됐다.
final class Claimed extends ClaimResult {
  const Claimed();
}

/// 이번 주에 이미 더 빠르거나 같은 1등이 있다.
final class NotFaster extends ClaimResult {
  const NotFaster(this.champion);
  final ChampEntry champion;
}

/// 서버 규칙이 거부했다: 시작 기록이 없거나, 시작부터 잰 시간과 기록이 맞지 않는다.
final class ClaimRejected extends ClaimResult {
  const ClaimRejected();
}

/// 도시 도전 서버. 모든 메서드는 throw 하지 않는다.
abstract interface class CityGateway {
  static const timeout = Duration(seconds: 8);

  /// 익명 uid.
  Future<LbResult<String>> ensureUser();

  /// `cityChamps/{champDoc}` 읽기.
  Future<LbResult<Champions>> champions(String champDoc);

  /// `cityStarts/{uid}/a/{attemptId}` 에 서버 시각으로 시작을 기록한다. 이미 있으면 실패.
  Future<LbResult<void>> begin(
    String uid,
    String attemptId, {
    required DateTime expireAt,
  });

  /// [CityPolicy.replaces] 일 때만 1등을 바꾼다 (트랜잭션). [week] 는 이번 주 키.
  Future<LbResult<ClaimResult>> claim(
    String champDoc,
    Difficulty d, {
    required String uid,
    required int ms,
    required String nick,
    required int attempt,
    required String week,
  });

  /// 내가 1등인 기록의 닉네임만 바꾼다.
  Future<LbResult<void>> updateNick(
    String champDoc,
    Difficulty d, {
    required String uid,
    required String nick,
  });
}

/// Firebase 없이 도는 메모리 서버. `firebase/firestore.rules` 의 도시 규칙을 흉내 낸다.
/// 테스트와, Firebase 를 설정하기 전 디버그 빌드에서 쓴다 (기록은 앱을 끄면 사라진다).
class LocalCityGateway implements CityGateway {
  LocalCityGateway({this.uid = 'local', DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final String uid;
  final DateTime Function() _now;

  /// true 면 모든 호출이 실패한다.
  bool offline = false;

  /// champDoc → 난이도 → 1등.
  final docs = <String, Map<Difficulty, ChampEntry>>{};

  /// `'$uid/$attemptId'` → 서버 시작 시각.
  final starts = <String, DateTime>{};

  int championsCalls = 0;
  int beginCalls = 0;
  int claimCalls = 0;
  int updateNickCalls = 0;

  void seed(String champDoc, Difficulty d, ChampEntry e) =>
      (docs[champDoc] ??= {})[d] = e;

  @override
  Future<LbResult<String>> ensureUser() async =>
      offline ? const LbFail() : LbOk(uid);

  @override
  Future<LbResult<Champions>> champions(String champDoc) async {
    championsCalls++;
    if (offline) return const LbFail();
    return LbOk(Map.of(docs[champDoc] ?? const {}));
  }

  @override
  Future<LbResult<void>> begin(
    String uid,
    String attemptId, {
    required DateTime expireAt,
  }) async {
    beginCalls++;
    final key = '$uid/$attemptId';
    // 규칙: 시작 기록은 이번 주 것만 만들 수 있다.
    if (offline ||
        starts.containsKey(key) ||
        attemptId.split('_').first != cityWeekKey(_now())) {
      return const LbFail();
    }
    starts[key] = _now();
    return const LbOk(null);
  }

  @override
  Future<LbResult<ClaimResult>> claim(
    String champDoc,
    Difficulty d, {
    required String uid,
    required int ms,
    required String nick,
    required int attempt,
    required String week,
  }) async {
    claimCalls++;
    if (offline) return const LbFail();
    final start = starts['$uid/${week}_${champDoc}_${d.name}_$attempt'];
    if (start == null ||
        week != cityWeekKey(_now()) ||
        !CityPolicy.validMs(d, ms) ||
        nick.length > CityPolicy.maxNick ||
        !CityPolicy.elapsedOk(
          serverElapsedMs: _now().difference(start).inMilliseconds,
          ms: ms,
        )) {
      return const LbOk(ClaimRejected());
    }
    final cur = docs[champDoc]?[d];
    if (!CityPolicy.replaces(
      championMs: cur?.ms,
      championWeek: cur?.week,
      week: week,
      ms: ms,
    )) {
      return LbOk(NotFaster(cur!));
    }
    seed(champDoc, d, ChampEntry(uid: uid, ms: ms, nick: nick, week: week));
    return const LbOk(Claimed());
  }

  @override
  Future<LbResult<void>> updateNick(
    String champDoc,
    Difficulty d, {
    required String uid,
    required String nick,
  }) async {
    updateNickCalls++;
    final cur = docs[champDoc]?[d];
    if (offline || cur == null || cur.uid != uid) return const LbFail();
    seed(
      champDoc,
      d,
      ChampEntry(uid: uid, ms: cur.ms, nick: nick, week: cur.week),
    );
    return const LbOk(null);
  }
}
