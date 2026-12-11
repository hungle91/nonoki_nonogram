import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/puzzle/grid_solver.dart';
import 'package:nonoki/puzzle/puzzle.dart';

void main() {
  test('clues are derived from the solution', () {
    final p = Puzzle.fromRows('a', ['11011', '00000', '10101']);
    expect(p.rowClues, [
      [2, 2],
      <int>[],
      [1, 1, 1],
    ]);
    expect(p.colClues[0], [1, 1]);
  });

  test('line-solvable puzzle is solved', () {
    final p = Puzzle.fromRows('cat', ['01110', '11011', '11111', '01110', '01010']);
    expect(solveGrid(p), SolveStatus.solved);
  });

  test('two-solution puzzle is stuck', () {
    final p = Puzzle.fromRows('diag', ['10', '01']);
    expect(solveGrid(p), SolveStatus.stuck);
  });

  test('isSolved ignores X marks', () {
    final p = Puzzle.fromRows('a', ['10', '01']);
    expect(isSolved(p, [Cell.filled, Cell.empty, Cell.unknown, Cell.filled]), isTrue);
    expect(isSolved(p, [Cell.filled, Cell.filled, Cell.unknown, Cell.filled]), isFalse);
  });
}
