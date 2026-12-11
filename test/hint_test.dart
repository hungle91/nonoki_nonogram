import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/puzzle/grid_solver.dart';
import 'package:nonoki/puzzle/line_solver.dart';
import 'package:nonoki/puzzle/puzzle.dart';

void main() {
  final p = Puzzle.fromRows('cat', ['01110', '11011', '11111', '01110', '01010']);
  List<Cell> empty() => List.filled(p.cellCount, Cell.unknown);

  test('a mistake is reported, no lines given', () {
    final cells = empty()..[0] = Cell.filled; // solution has 0 there
    expect(hasMistake(p, cells), isTrue);
    final x = empty()..[1] = Cell.empty; // solution has 1 there
    expect(hasMistake(p, x), isTrue);
  });

  test('clean partial board has at least one deducible line', () {
    // Fill cells one by one in solution order; at every clean, unsolved step
    // the hint must offer something (system-design.md 5.3).
    final cells = empty();
    for (var i = 0; i < p.cellCount; i++) {
      expect(hasMistake(p, cells), isFalse);
      if (!isSolved(p, cells)) expect(deducibleLines(p, cells), isNotEmpty);
      cells[i] = p.solution[i] ? Cell.filled : Cell.empty;
    }
  });

  test('only truly deducible lines are returned', () {
    final cells = empty();
    for (final l in deducibleLines(p, cells)) {
      final idx = p.indexesOf(l);
      final before = [for (final i in idx) cells[i]];
      final after = solveLine(p.clueOf(l), before)!;
      expect(after, isNot(equals(before)), reason: '$l');
    }
    // Row 2 (clue 5) is fully forced from nothing; a row of `[1,1]` in 5 cells is not.
    expect(deducibleLines(p, cells), contains((isRow: true, index: 2)));
    expect(deducibleLines(p, cells), isNot(contains((isRow: true, index: 4))));
  });
}
