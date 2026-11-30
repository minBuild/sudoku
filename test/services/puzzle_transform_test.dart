import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/puzzle_transform.dart';
import 'package:sudoku/services/sudoku_generator.dart';

bool _validSolution(List<List<int>> g) {
  bool ok(Iterable<int> xs) => xs.toSet().length == 9 && !xs.contains(0);
  for (var i = 0; i < 9; i++) {
    if (!ok(g[i])) return false;
    if (!ok([for (var r = 0; r < 9; r++) g[r][i]])) return false;
    final br = i ~/ 3 * 3, bc = i % 3 * 3;
    if (!ok([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) g[br + r][bc + c],
    ])) {
      return false;
    }
  }
  return true;
}

void main() {
  final gen = SudokuGenerator(rand: Random(7));
  final base = gen.generate(Difficulty.hard, budget: null);
  int givens(List<List<int>> g) =>
      g.expand((r) => r).where((v) => v != 0).length;

  test('변환해도 올바른 퍼즐: 정답은 완성판, 주어진 수는 정답과 같고 개수가 같다', () {
    for (var seed = 0; seed < 30; seed++) {
      final t = transformPuzzle(base, Random(seed));
      expect(_validSolution(t.solution), isTrue, reason: 'seed $seed');
      expect(givens(t.initial), givens(base.initial), reason: 'seed $seed');
      for (var r = 0; r < 9; r++) {
        for (var c = 0; c < 9; c++) {
          final v = t.initial[r][c];
          if (v != 0) expect(v, t.solution[r][c]);
        }
      }
    }
  });

  test('해가 하나뿐인 것이 유지된다', () {
    for (var seed = 0; seed < 5; seed++) {
      final t = transformPuzzle(base, Random(seed));
      expect(gen.countSolutions(t.initial), 1, reason: 'seed $seed');
    }
  });

  test('시도마다 모양이 다르다 (캡처한 답이 맞지 않는다)', () {
    final shapes = {
      for (var seed = 0; seed < 20; seed++)
        transformPuzzle(base, Random(seed)).initial.expand((r) => r).join(),
    };
    expect(shapes.length, 20);
    expect(shapes, isNot(contains(base.initial.expand((r) => r).join())));
  });

  test('원본을 바꾸지 않는다', () {
    final before = base.initial.expand((r) => r).join();
    transformPuzzle(base, Random(1));
    expect(base.initial.expand((r) => r).join(), before);
  });
}
