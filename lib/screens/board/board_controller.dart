import 'package:flutter/foundation.dart';

import '../../data/analytics.dart';
import '../../data/progress_store.dart';
import '../../puzzle/grid_solver.dart';
import '../../puzzle/puzzle.dart';

enum Tool { fill, x }

enum HintResult { mistake, lines }

typedef _Change = ({int index, Cell before, Cell after});

/// One open puzzle: cells, tool, undo/redo, timer, hint (system-design.md 8, 10).
class BoardController extends ChangeNotifier {
  BoardController({
    required this.puzzle,
    required this.progress,
    required this.analytics,
    this.mosaicId = '',
    this.isDaily = false,
  }) : cells = decodeCells(progress[puzzle.id]?.cells, puzzle.cellCount) ??
            List.filled(puzzle.cellCount, Cell.unknown) {
    seconds = progress[puzzle.id]?.seconds ?? 0;
    // Also marks this puzzle as `last` for the Continue button.
    progress.update(puzzle.id, (p) => p.startedAt ??= DateTime.now());
    if (!cells.any((c) => c != Cell.unknown)) _logStart();
  }

  final Puzzle puzzle;
  final ProgressStore progress;
  final Analytics analytics;
  final String mosaicId;
  final bool isDaily;
  final List<Cell> cells;

  Tool tool = Tool.fill;

  void setTool(Tool t) {
    tool = t;
    notifyListeners();
  }
  int seconds = 0;
  bool zoomLogged = false;

  /// Lines highlighted by the last hint; cleared by the next stroke.
  List<LineRef> hintLines = const [];
  int hintGeneration = 0;

  /// Called once per cell a stroke changes, for haptics and sound.
  VoidCallback? onCellChanged;

  final _undo = <List<_Change>>[];
  final _redo = <List<_Change>>[];

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  bool get completedBefore => progress[puzzle.id]?.completed ?? false;
  String get size => '${puzzle.width}x${puzzle.height}';

  // Current stroke.
  int? _start;
  Cell _from = Cell.unknown, _to = Cell.unknown;
  bool? _lockRow;
  final _stroke = <int, Cell>{}; // index -> state before the stroke

  /// The first cell fixes the action: unknown → the tool's mark, the tool's
  /// mark → unknown, the other mark → the tool's mark.
  void beginStroke(int index) {
    final toolCell = tool == Tool.fill ? Cell.filled : Cell.empty;
    _start = index;
    _from = cells[index];
    _to = _from == toolCell ? Cell.unknown : toolCell;
    _lockRow = null;
    _stroke.clear();
    _apply(index);
    notifyListeners();
  }

  /// Locks to the row or column of the second cell, then changes only cells
  /// in that line whose state equals the first cell's state before the stroke.
  void extendStroke(int row, int col) {
    final start = _start;
    if (start == null) return;
    final sr = start ~/ puzzle.width, sc = start % puzzle.width;
    row = row.clamp(0, puzzle.height - 1);
    col = col.clamp(0, puzzle.width - 1);
    if (row == sr && col == sc) return;
    _lockRow ??= (col - sc).abs() >= (row - sr).abs();
    final from = _lockRow! ? sc : sr, to = _lockRow! ? col : row;
    final step = to >= from ? 1 : -1;
    for (var i = from; i != to + step; i += step) {
      _apply(_lockRow! ? sr * puzzle.width + i : i * puzzle.width + sc);
    }
    notifyListeners();
  }

  void _apply(int index) {
    if (_stroke.containsKey(index) || cells[index] != _from) return;
    _stroke[index] = cells[index];
    cells[index] = _to;
    onCellChanged?.call();
  }

  /// A second finger landed: the stroke is reverted.
  void cancelStroke() {
    _stroke.forEach((i, before) => cells[i] = before);
    _stroke.clear();
    _start = null;
    notifyListeners();
  }

  /// Ends the stroke. Returns true when the board is now solved.
  bool endStroke() {
    if (_start == null) return false;
    _start = null;
    if (_stroke.isEmpty) return false;
    _undo.add([
      for (final MapEntry(key: i, value: before) in _stroke.entries)
        (index: i, before: before, after: cells[i]),
    ]);
    _stroke.clear();
    _redo.clear();
    hintLines = const [];
    _save();
    notifyListeners();
    return isSolved(puzzle, cells);
  }

  bool undo() => _move(_undo, _redo, undo: true);
  bool redo() => _move(_redo, _undo, undo: false);

  bool _move(List<List<_Change>> from, List<List<_Change>> to, {required bool undo}) {
    if (from.isEmpty) return false;
    final step = from.removeLast();
    for (final c in step.reversed) {
      cells[c.index] = undo ? c.before : c.after;
    }
    to.add(step);
    hintLines = const [];
    _save(undo: undo);
    notifyListeners();
    return isSolved(puzzle, cells);
  }

  HintResult hint() {
    analytics.hintUsed(puzzle.id);
    progress.update(puzzle.id, (p) => p.hints++);
    if (hasMistake(puzzle, cells)) {
      hintLines = const [];
      notifyListeners();
      return HintResult.mistake;
    }
    hintLines = deducibleLines(puzzle, cells);
    hintGeneration++;
    notifyListeners();
    return HintResult.lines;
  }

  /// Sets completedAt the first time and logs puzzle_complete.
  /// Returns true when this is the first completion.
  bool complete() {
    final first = !completedBefore;
    persist();
    if (first) progress.update(puzzle.id, (p) => p.completedAt = DateTime.now());
    final p = progress[puzzle.id]!;
    analytics.puzzleComplete(
      id: puzzle.id,
      size: size,
      seconds: seconds,
      hints: p.hints,
      undos: p.undos,
      mosaicId: mosaicId,
    );
    progress.flush();
    return first;
  }

  /// "Play again": resets cells only; completedAt stays.
  void playAgain() {
    cells.fillRange(0, cells.length, Cell.unknown);
    _undo.clear();
    _redo.clear();
    hintLines = const [];
    _save();
    _logStart();
    notifyListeners();
  }

  /// Writes the timer into progress (on pause and on close).
  void persist() => progress.update(puzzle.id, (p) => p.seconds = seconds);

  void _save({bool undo = false}) => progress.update(puzzle.id, (p) {
        p.cells = encodeCells(cells);
        p.seconds = seconds;
        if (undo) p.undos++;
      });

  void _logStart() => analytics.puzzleStart(puzzle.id, size, isDaily);
}
