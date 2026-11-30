import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../models/difficulty.dart';
import '../sudoku_generator.dart';

/// 도시 도전 난이도. 전문가는 지옥과 실제 빈칸 수가 거의 같아 뺀다.
const cityDifficulties = [
  Difficulty.easy,
  Difficulty.normal,
  Difficulty.hard,
  Difficulty.hell,
];

const _dayMs = 86400000;

/// 7일 (ms). 규칙의 `weekOf` 와 같은 값이다.
const cityWeekMs = 7 * _dayMs;

/// 1970-01-01 은 목요일이라 3일을 더해 경계를 월요일에 맞춘다. 규칙의 `weekOf` 와 같은 값이다.
const cityWeekOffsetMs = 3 * _dayMs;

/// 도시 도전 주 키 (`2971`): 1970-01-05(월)부터 센 주 번호.
/// 경계는 매주 월요일 00:00 UTC (= 한국 시간 09:00)로 주간 대결과 같다.
/// 서버 규칙(`firebase/firestore.rules` `weekOf`)이 같은 식으로 계산하므로 바꾸면 같이 바꾼다.
String cityWeekKey(DateTime t) =>
    '${(t.toUtc().millisecondsSinceEpoch + cityWeekOffsetMs) ~/ cityWeekMs}';

final _weekRe = RegExp(r'^\d{4,6}$');

/// 그 주가 시작하는 시각 (월요일 00:00 UTC).
DateTime cityWeekStartUtc(String key) {
  if (!_weekRe.hasMatch(key)) throw FormatException('주 키 형식 오류', key);
  return DateTime.fromMillisecondsSinceEpoch(
    int.parse(key) * cityWeekMs - cityWeekOffsetMs,
    isUtc: true,
  );
}

/// 그 주가 끝나는 시각 (다음 월요일 00:00 UTC).
DateTime cityWeekEndUtc(String key) =>
    cityWeekStartUtc(key).add(const Duration(days: 7));

/// 직전 주 키.
String previousCityWeekKey(String key) {
  cityWeekStartUtc(key); // 형식 검사
  return '${int.parse(key) - 1}';
}

/// `'$week|$cityId|${d.name}'` 의 UTF-8 바이트에 FNV-1a 32bit. 모두에게 같은 기본 퍼즐.
int citySeed(String week, String cityId, Difficulty d) {
  var h = 0x811C9DC5;
  for (final b in utf8.encode('$week|$cityId|${d.name}')) {
    h ^= b;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// 주 × 도시 × 난이도 보드 1개. 1등 기록은 도시마다 하나라 주가 바뀌어도 남는다([champDoc]).
@immutable
class CityBoard {
  const CityBoard(this.week, this.cityId, this.difficulty);

  /// [cityWeekKey].
  final String week;
  final String cityId;
  final Difficulty difficulty;

  static final idRe = RegExp(
    r'^(\d{4,6})_([a-z0-9-]{2,40})_(easy|normal|hard|hell)_g(\d+)$',
  );

  /// 로컬 기록·세이브 키 (`2971_seoul-kr_hard_g1`).
  String get id => '${week}_${cityId}_${difficulty.name}_g$kGeneratorVersion';

  /// 서버의 1등 문서 ID. 도시마다 1개, 난이도 4개 필드 (`seoul-kr_g1`).
  /// 주가 바뀌어도 같은 문서라서, 새 기록이 나오기 전까지 지난 1등이 남아 있다.
  String get champDoc => champDocOf(cityId);

  static String champDocOf(String cityId) => '${cityId}_g$kGeneratorVersion';

  /// 서버의 시작 기록 문서 ID. 주·시도마다 다르다 (`2971_seoul-kr_g1_hard_0`).
  String attemptId(int attempt) =>
      '${week}_${champDoc}_${difficulty.name}_$attempt';

  int get seed => citySeed(week, cityId, difficulty);

  /// 모두에게 같은 기본 퍼즐. 실제 판은 시도마다 [transformPuzzle] 로 모양을 바꾼다.
  PuzzleRequest get request => PuzzleRequest(difficulty, seed: seed);

  /// 형식이 맞지 않으면 null. 생성기 버전은 id 문자열로만 비교한다.
  static CityBoard? parse(String id) {
    final m = idRe.firstMatch(id);
    if (m == null) return null;
    final d = Difficulty.values.asNameMap()[m.group(3)];
    return d == null ? null : CityBoard(m.group(1)!, m.group(2)!, d);
  }

  @override
  bool operator ==(Object other) =>
      other is CityBoard &&
      other.week == week &&
      other.cityId == cityId &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(week, cityId, difficulty);
}

/// 진행 중인 도시 도전 1판. 일시정지가 없고 시간은 [startedAt] 부터 흐른다.
@immutable
class CityChallenge {
  const CityChallenge({
    required this.board,
    required this.attempt,
    required this.startedAt,
  });

  final CityBoard board;

  /// 서버 시작 기록 번호. 0 이 무료 첫 도전.
  final int attempt;

  /// 서버가 시작을 기록한 직후의 기기 시각.
  final DateTime startedAt;
}

/// `firebase/firestore.rules` 의 도시 규칙을 옮긴 것. 규칙을 바꾸면 이 파일과 테스트도 바꾼다.
abstract final class CityPolicy {
  /// 사람이 낼 수 없는 기록을 막는 난이도별 하한.
  static const floorMs = {
    Difficulty.easy: 30000,
    Difficulty.normal: 45000,
    Difficulty.hard: 60000,
    Difficulty.hell: 90000,
  };

  static const maxMs = 86400000;

  /// 서버 시작 기록부터 제출까지 걸린 시간이 기록보다 이만큼 넘으면 거부한다.
  /// (네트워크 지연 여유. 일시정지·시계 조작은 이 차이를 넘는다.)
  static const toleranceMs = 30000;

  /// 앱에서 제출을 다시 시도하는 마감 (클리어 후).
  static const submitWindow = Duration(seconds: 20);

  static const maxNick = 48;

  static bool validMs(Difficulty d, int ms) {
    final floor = floorMs[d];
    return floor != null && ms >= floor && ms <= maxMs;
  }

  /// 1등을 바꾸는가. 매주 초기화하므로 1등이 없거나, 지난주 이전 1등이면([championWeek] 이 다름)
  /// 시간과 상관없이 바꾸고, 이번 주 1등이면 더 빠를 때만 바꾼다.
  static bool replaces({
    required int? championMs,
    required String? championWeek,
    required String week,
    required int ms,
  }) => championMs == null || championWeek != week || ms < championMs;

  /// 서버가 잰 경과(시작 기록 → 제출)가 기록보다 [toleranceMs] 넘게 길면 거부.
  static bool elapsedOk({required int serverElapsedMs, required int ms}) =>
      serverElapsedMs <= ms + toleranceMs;
}
