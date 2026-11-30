import 'dart:math';

import '../models/sudoku_puzzle.dart';

/// 스도쿠 대칭 변환: 숫자 바꾸기, 전치, 밴드·스택 순서, 밴드 안 행·스택 안 열 순서.
///
/// 해가 하나뿐인 것과 풀이에 필요한 기법(난이도)은 그대로이고 모양만 달라진다.
/// 도시 도전은 모두 같은 기본 퍼즐을 시도마다 다르게 변환해 보여 주므로,
/// 화면을 캡처해 따로 풀어 온 답이나 다른 사람이 공유한 답은 맞지 않는다.
SudokuPuzzle transformPuzzle(SudokuPuzzle p, Random rng) {
  final digits = List<int>.generate(9, (i) => i + 1)..shuffle(rng);
  final transpose = rng.nextBool();
  List<int> perm3() => [0, 1, 2]..shuffle(rng);
  final bands = perm3(), stacks = perm3();
  final rowsIn = [perm3(), perm3(), perm3()];
  final colsIn = [perm3(), perm3(), perm3()];

  int srcRow(int r) => bands[r ~/ 3] * 3 + rowsIn[r ~/ 3][r % 3];
  int srcCol(int c) => stacks[c ~/ 3] * 3 + colsIn[c ~/ 3][c % 3];

  List<List<int>> map(List<List<int>> g) => List.generate(
    9,
    (r) => List.generate(9, (c) {
      final sr = srcRow(r), sc = srcCol(c);
      final v = transpose ? g[sc][sr] : g[sr][sc];
      return v == 0 ? 0 : digits[v - 1];
    }),
  );

  return SudokuPuzzle(initial: map(p.initial), solution: map(p.solution));
}
