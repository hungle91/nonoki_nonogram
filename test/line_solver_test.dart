import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/puzzle/line_solver.dart';
import 'package:nonoki/puzzle/puzzle.dart';

List<Cell> line(String s) => [
      for (final ch in s.split(''))
        ch == '#' ? Cell.filled : ch == 'x' ? Cell.empty : Cell.unknown,
    ];

String show(List<Cell>? l) =>
    l == null ? 'null' : l.map((c) => c == Cell.filled ? '#' : c == Cell.empty ? 'x' : '.').join();

void main() {
  final cases = <(List<int>, String, String)>[
    ([5], '.....', '#####'),
    ([], '.....', 'xxxxx'),
    ([3], '.....', '..#..'),
    ([4], '.....', '.###.'),
    ([2, 2], '.....', '##x##'),
    ([1, 1, 1], '.....', '#x#x#'),
    ([1], '..#..', 'xx#xx'),
    ([2], 'x...x', 'x.#.x'),
    ([3], '#....', '###xx'),
    ([1, 3], '.......', '....#..'),
    ([1, 3], '#......', '#x..#..'),
  ];
  for (final (clue, input, want) in cases) {
    test('$clue on $input', () {
      expect(show(solveLine(clue, line(input))), want);
    });
  }

  test('contradiction returns null', () {
    expect(solveLine([3], line('#x#..')), isNull);
    expect(solveLine([], line('..#..')), isNull);
    expect(solveLine([2, 2], line('....')), isNull);
  });
}
