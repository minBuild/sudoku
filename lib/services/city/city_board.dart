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

/// UTC 기준 달 키 (`2026-12`). 경계는 매월 1일 00:00 UTC (= 한국 시간 09:00).
String monthKey(DateTime t) {
  final u = t.toUtc();
  return '${u.year}-${u.month.toString().padLeft(2, '0')}';
}

final _monthRe = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

/// 그 달이 끝나는 시각 (다음 달 1일 00:00 UTC).
DateTime monthEndUtc(String key) {
  final m = _monthRe.firstMatch(key);
  if (m == null) throw FormatException('달 키 형식 오류', key);
  return DateTime.utc(int.parse(m.group(1)!), int.parse(m.group(2)!) + 1);
}

/// 직전 달 키.
String previousMonthKey(String key) {
  final end = monthEndUtc(key);
  return monthKey(DateTime.utc(end.year, end.month - 2));
}

/// `'$month|$cityId|${d.name}'` 의 UTF-8 바이트에 FNV-1a 32bit. 모두에게 같은 기본 퍼즐.
int citySeed(String month, String cityId, Difficulty d) {
  var h = 0x811C9DC5;
  for (final b in utf8.encode('$month|$cityId|${d.name}')) {
    h ^= b;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// 달 × 도시 × 난이도 보드 1개.
@immutable
class CityBoard {
  const CityBoard(this.month, this.cityId, this.difficulty);

  final String month;
  final String cityId;
  final Difficulty difficulty;

  static final idRe = RegExp(
    r'^(\d{4}-(?:0[1-9]|1[0-2]))_([a-z0-9-]{2,40})_(easy|normal|hard|hell)_g(\d+)$',
  );

  /// 로컬 기록·세이브 키 (`2026-12_seoul-kr_hard_g1`).
  String get id => '${month}_${cityId}_${difficulty.name}_g$kGeneratorVersion';

  /// 서버의 1등 문서 ID. 난이도 4개가 한 문서에 있다 (`2026-12_seoul-kr_g1`).
  String get champDoc => '${month}_${cityId}_g$kGeneratorVersion';

  /// 서버의 시작 기록 문서 ID. 시도마다 다르다.
  String attemptId(int attempt) => '${champDoc}_${difficulty.name}_$attempt';

  int get seed => citySeed(month, cityId, difficulty);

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
      other.month == month &&
      other.cityId == cityId &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(month, cityId, difficulty);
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

  /// 1등이 없거나 더 빠를 때만 바꾼다.
  static bool beats({required int? championMs, required int ms}) =>
      championMs == null || ms < championMs;

  /// 서버가 잰 경과(시작 기록 → 제출)가 기록보다 [toleranceMs] 넘게 길면 거부.
  static bool elapsedOk({required int serverElapsedMs, required int ms}) =>
      serverElapsedMs <= ms + toleranceMs;
}
