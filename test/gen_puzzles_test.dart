import 'package:flutter_test/flutter_test.dart';

import '../tool/gen_puzzles.dart';

void main() {
  // A 15x15 line-solvable piece: a filled frame.
  final frame = [
    '111111111111111',
    for (var i = 0; i < 13; i++) '100000000000001',
    '111111111111111',
  ];
  final blank = List.filled(15, '0' * 15);
  // Two diagonal cells: the other diagonal fits the same clues.
  final multi = [...blank]
    ..[0] = '1${'0' * 14}'
    ..[1] = '01${'0' * 13}';

  List<String> stitch(List<List<String>> row) =>
      [for (var y = 0; y < 15; y++) row.map((p) => p[y]).join()];

  test('30x30 mask cuts into 4 pieces in the right positions', () {
    final marked = [...frame]..[1] = '110000000000001';
    final rows = [...stitch([frame, marked]), ...stitch([frame, frame])];
    final pieces = cutPieces('m', rows);
    expect(pieces.map((p) => (p.row, p.col)), [(0, 0), (0, 1), (1, 0), (1, 1)]);
    expect(pieces.map((p) => p.id), ['m#r0c0', 'm#r0c1', 'm#r1c0', 'm#r1c1']);
    expect(pieces[1].rows, marked);
    expect(pieceProblems(pieces), isEmpty);
  });

  test('blank, fully filled and multi-solution pieces are reported with position', () {
    final full = List.filled(15, '1' * 15);
    final rows = [...stitch([frame, blank]), ...stitch([full, multi])];
    expect(pieceProblems(cutPieces('m', rows)), [
      'piece r0c1 is blank',
      'piece r1c0 is fully filled',
      'piece r1c1 is not line-solvable',
    ]);
  });
}
