import 'dart:typed_data';

import '../services/city/city_board.dart';
import '../services/weekly/weekly_board.dart';
import 'difficulty.dart';

/// 진행 중인 판 1개의 직렬화 형식 (v1).
///
/// `notes[i]` 의 bit n-1 이 숫자 n 의 메모다.
class SavedGame {
  static const version = 1;

  final Difficulty difficulty;
  final Uint8List solution;
  final Uint8List initial;
  final Uint8List current;
  final Uint16List notes;
  final int elapsedMs;
  final int wrongCount;
  final bool instantCheck;
  final bool icEverOff;
  final DateTime savedAt;

  /// 주간 판이면 보드 ID (`WeeklyBoard.id`). 일반 판은 null.
  final String? weeklyBoard;

  /// 이 판에서 쓴 힌트 수.
  final int hintsUsed;

  /// 도시 도전이면 보드·시도·시작 시각. 일반 판은 null.
  final CityChallenge? challenge;

  SavedGame({
    required this.difficulty,
    required this.solution,
    required this.initial,
    required this.current,
    required this.notes,
    required this.elapsedMs,
    required this.wrongCount,
    required this.instantCheck,
    required this.icEverOff,
    required this.savedAt,
    this.weeklyBoard,
    this.hintsUsed = 0,
    this.challenge,
  });

  /// 빈칸 중 채워진 비율 (0.0 ~ 1.0).
  double get filledRatio {
    var holes = 0;
    var filled = 0;
    for (var i = 0; i < 81; i++) {
      if (initial[i] != 0) continue;
      holes++;
      if (current[i] != 0) filled++;
    }
    return holes == 0 ? 1 : filled / holes;
  }

  Map<String, dynamic> toJson() => {
    'v': version,
    'd': difficulty.name,
    'sol': _encode(solution),
    'init': _encode(initial),
    'cur': _encode(current),
    'notes': notes.toList(),
    'elapsedMs': elapsedMs,
    'wrongCount': wrongCount,
    'instantCheck': instantCheck,
    'icEverOff': icEverOff,
    'savedAt': savedAt.toIso8601String(),
    'wk': ?weeklyBoard,
    'hints': hintsUsed,
    if (challenge case final ch?) ...{
      'cb': ch.board.id,
      'ca': ch.attempt,
      'cs': ch.startedAt.millisecondsSinceEpoch,
    },
  };

  /// 형식이 맞지 않으면 null.
  static SavedGame? tryFromJson(Map<dynamic, dynamic> json) {
    try {
      if (json['v'] != version) return null;
      final d = Difficulty.values.asNameMap()[json['d']];
      if (d == null) return null;

      final sol = _decode(json['sol'], min: 1);
      final init = _decode(json['init'], min: 0);
      final cur = _decode(json['cur'], min: 0);
      if (sol == null || init == null || cur == null) return null;

      final rawNotes = json['notes'];
      if (rawNotes is! List || rawNotes.length != 81) return null;
      final notes = Uint16List(81);
      for (var i = 0; i < 81; i++) {
        final n = rawNotes[i];
        if (n is! int || n < 0 || n > 0x1FF) return null;
        notes[i] = n;
      }

      for (var i = 0; i < 81; i++) {
        if (init[i] != 0 && init[i] != sol[i]) return null;
        if (init[i] != 0 && cur[i] != init[i]) return null;
      }

      final elapsedMs = json['elapsedMs'];
      final wrongCount = json['wrongCount'];
      if (elapsedMs is! int || elapsedMs < 0) return null;
      if (wrongCount is! int || wrongCount < 0) return null;

      final wk = json['wk'];
      if (wk != null && (wk is! String || !WeeklyBoard.idRe.hasMatch(wk))) {
        return null;
      }
      final hints = json['hints'] as int? ?? 0;
      if (hints < 0) return null;

      CityChallenge? challenge;
      final cb = json['cb'];
      if (cb != null) {
        final board = cb is String ? CityBoard.parse(cb) : null;
        final ca = json['ca'], cs = json['cs'];
        if (board == null || board.difficulty != d) return null;
        if (ca is! int || ca < 0 || cs is! int || cs < 0) return null;
        challenge = CityChallenge(
          board: board,
          attempt: ca,
          startedAt: DateTime.fromMillisecondsSinceEpoch(cs, isUtc: true),
        );
      }

      return SavedGame(
        difficulty: d,
        solution: sol,
        initial: init,
        current: cur,
        notes: notes,
        elapsedMs: elapsedMs,
        wrongCount: wrongCount,
        instantCheck: json['instantCheck'] as bool? ?? true,
        icEverOff: json['icEverOff'] as bool? ?? false,
        savedAt:
            DateTime.tryParse(json['savedAt'] as String? ?? '') ??
            DateTime.now(),
        weeklyBoard: wk as String?,
        hintsUsed: hints,
        challenge: challenge,
      );
    } catch (_) {
      return null;
    }
  }

  static String _encode(Uint8List cells) => cells.join();

  static Uint8List? _decode(Object? raw, {required int min}) {
    if (raw is! String || raw.length != 81) return null;
    final out = Uint8List(81);
    for (var i = 0; i < 81; i++) {
      final v = raw.codeUnitAt(i) - 0x30;
      if (v < min || v > 9) return null;
      out[i] = v;
    }
    return out;
  }
}
