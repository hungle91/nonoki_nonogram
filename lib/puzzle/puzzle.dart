/// Pure Dart puzzle model. Imports nothing from Flutter (system-design.md section 3).
library;

/// One board cell. [empty] is the player's X mark.
enum Cell { unknown, filled, empty }

/// A row (`isRow`) or column of a board.
typedef LineRef = ({bool isRow, int index});

class Puzzle {
  Puzzle({
    required this.id,
    required this.width,
    required this.height,
    required this.solution,
  })  : assert(solution.length == width * height),
        rowClues = [
          for (var r = 0; r < height; r++)
            cluesOf([for (var c = 0; c < width; c++) solution[r * width + c]]),
        ],
        colClues = [
          for (var c = 0; c < width; c++)
            cluesOf([for (var r = 0; r < height; r++) solution[r * width + c]]),
        ];

  /// [rows] holds one string per row, `1` = filled.
  factory Puzzle.fromRows(String id, List<String> rows) {
    final height = rows.length;
    final width = height == 0 ? 0 : rows.first.length;
    if (rows.any((r) => r.length != width || r.contains(RegExp('[^01]')))) {
      throw FormatException('Bad rows in puzzle $id');
    }
    return Puzzle(
      id: id,
      width: width,
      height: height,
      solution: [for (final r in rows) for (final ch in r.split('')) ch == '1'],
    );
  }

  final String id;
  final int width, height;

  /// Row-major, `width * height`.
  final List<bool> solution;

  /// Derived from [solution], never stored, so a clue cannot disagree with it.
  final List<List<int>> rowClues;
  final List<List<int>> colClues;

  int get cellCount => width * height;

  List<int> clueOf(LineRef line) =>
      line.isRow ? rowClues[line.index] : colClues[line.index];

  /// Cell indexes of [line], in order.
  List<int> indexesOf(LineRef line) => line.isRow
      ? [for (var c = 0; c < width; c++) line.index * width + c]
      : [for (var r = 0; r < height; r++) r * width + line.index];

  Iterable<LineRef> get lines sync* {
    for (var r = 0; r < height; r++) {
      yield (isRow: true, index: r);
    }
    for (var c = 0; c < width; c++) {
      yield (isRow: false, index: c);
    }
  }
}

/// Block lengths of [line]. An empty line has no blocks: `[]`.
List<int> cluesOf(List<bool> line) {
  final clues = <int>[];
  var run = 0;
  for (final filled in line) {
    if (filled) {
      run++;
    } else if (run > 0) {
      clues.add(run);
      run = 0;
    }
  }
  if (run > 0) clues.add(run);
  return clues;
}
