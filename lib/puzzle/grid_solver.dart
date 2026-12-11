import 'line_solver.dart';
import 'puzzle.dart';

enum SolveStatus { solved, stuck, contradiction }

/// Line-solves [p] from an empty grid. The build accepts a puzzle only on
/// [SolveStatus.solved] (system-design.md D5).
SolveStatus solveGrid(Puzzle p) {
  final cells = List<Cell>.filled(p.cellCount, Cell.unknown);
  var changed = true;
  while (changed) {
    changed = false;
    for (final line in p.lines) {
      final idx = p.indexesOf(line);
      final solved = solveLine(p.clueOf(line), [for (final i in idx) cells[i]]);
      if (solved == null) return SolveStatus.contradiction;
      for (var n = 0; n < idx.length; n++) {
        if (cells[idx[n]] != solved[n]) {
          cells[idx[n]] = solved[n];
          changed = true;
        }
      }
    }
  }
  return cells.contains(Cell.unknown) ? SolveStatus.stuck : SolveStatus.solved;
}

/// True when a cell is filled where the solution is empty, or X where it is filled.
bool hasMistake(Puzzle p, List<Cell> cells) {
  for (var i = 0; i < p.cellCount; i++) {
    if (cells[i] == Cell.filled && !p.solution[i]) return true;
    if (cells[i] == Cell.empty && p.solution[i]) return true;
  }
  return false;
}

/// Every row and column where [solveLine] sets at least one cell the player
/// left unknown. Never empty for a line-solvable puzzle whose board has no
/// mistake and is not solved (system-design.md section 5.3).
List<LineRef> deducibleLines(Puzzle p, List<Cell> cells) => [
      for (final line in p.lines)
        if (_deducible(p, line, cells)) line,
    ];

bool _deducible(Puzzle p, LineRef line, List<Cell> cells) {
  final current = [for (final i in p.indexesOf(line)) cells[i]];
  final solved = solveLine(p.clueOf(line), current);
  if (solved == null) return false;
  for (var n = 0; n < current.length; n++) {
    if (current[n] == Cell.unknown && solved[n] != Cell.unknown) return true;
  }
  return false;
}

/// Filled set equals the solution; X marks are ignored (D14).
bool isSolved(Puzzle p, List<Cell> cells) {
  for (var i = 0; i < p.cellCount; i++) {
    if ((cells[i] == Cell.filled) != p.solution[i]) return false;
  }
  return true;
}
