import 'puzzle.dart';

/// Returns the line with every forced cell set, or null if no
/// arrangement of [clue] fits [line] (a contradiction).
///
/// Dynamic programming over (cell position, clue index): a forward pass marks
/// which prefixes can hold the first j blocks, a backward pass which suffixes
/// can hold the rest. A cell is forced when every valid arrangement agrees on it.
List<Cell>? solveLine(List<int> clue, List<Cell> line) {
  final n = line.length;
  final k = clue.length;

  // blocked[i] = number of X cells in [0, i): a block fits where none lie.
  final blocked = List<int>.filled(n + 1, 0);
  for (var i = 0; i < n; i++) {
    blocked[i + 1] = blocked[i] + (line[i] == Cell.empty ? 1 : 0);
  }
  bool canEmpty(int i) => line[i] != Cell.filled;
  bool fits(int start, int len) =>
      start + len <= n && blocked[start + len] - blocked[start] == 0;
  // A block at [start, start+len) is followed by the end or an empty separator.
  int? after(int start, int len) {
    final end = start + len;
    if (end == n) return n;
    return canEmpty(end) ? end + 1 : null;
  }

  // fwd[i][j]: cells [0, i) can hold exactly blocks [0, j), with i at a block boundary.
  final fwd = List.generate(n + 1, (_) => List<bool>.filled(k + 1, false));
  fwd[0][0] = true;
  for (var i = 0; i < n; i++) {
    for (var j = 0; j <= k; j++) {
      if (!fwd[i][j]) continue;
      if (canEmpty(i)) fwd[i + 1][j] = true;
      if (j < k && fits(i, clue[j])) {
        final next = after(i, clue[j]);
        if (next != null) fwd[next][j + 1] = true;
      }
    }
  }

  // bwd[i][j]: cells [i, n) can hold exactly blocks [j, k).
  final bwd = List.generate(n + 1, (_) => List<bool>.filled(k + 1, false));
  bwd[n][k] = true;
  for (var i = n - 1; i >= 0; i--) {
    for (var j = k; j >= 0; j--) {
      var ok = canEmpty(i) && bwd[i + 1][j];
      if (!ok && j < k && fits(i, clue[j])) {
        final next = after(i, clue[j]);
        ok = next != null && bwd[next][j + 1];
      }
      bwd[i][j] = ok;
    }
  }
  if (!bwd[0][0]) return null;

  final mayFill = List<bool>.filled(n, false);
  final mayEmpty = List<bool>.filled(n, false);
  for (var i = 0; i < n; i++) {
    for (var j = 0; j <= k; j++) {
      if (!fwd[i][j]) continue;
      if (canEmpty(i) && bwd[i + 1][j]) mayEmpty[i] = true;
      if (j < k && fits(i, clue[j])) {
        final next = after(i, clue[j]);
        if (next != null && bwd[next][j + 1]) {
          for (var c = i; c < i + clue[j]; c++) {
            mayFill[c] = true;
          }
          if (next == i + clue[j] + 1) mayEmpty[i + clue[j]] = true;
        }
      }
    }
  }

  return [
    for (var i = 0; i < n; i++)
      mayFill[i] && !mayEmpty[i]
          ? Cell.filled
          : mayEmpty[i] && !mayFill[i]
              ? Cell.empty
              : line[i],
  ];
}
