import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/data/analytics.dart';
import 'package:nonoki/data/progress_store.dart';
import 'package:nonoki/puzzle/puzzle.dart';
import 'package:nonoki/screens/board/board_controller.dart';

void main() {
  late Directory dir;
  late BoardController c;
  late ProgressStore progress;
  final p = Puzzle.fromRows('cat', ['01110', '11011', '11111', '01110', '01010']);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('nonoki');
    progress = await ProgressStore.open(dir, Analytics(null));
    c = BoardController(puzzle: p, progress: progress, analytics: Analytics(null));
  });
  tearDown(() async {
    await progress.flush();
    progress.dispose();
    dir.deleteSync(recursive: true);
  });

  void tap(int i) {
    c.beginStroke(i);
    c.endStroke();
  }

  test('50 undos return to the initial state', () {
    final rnd = Random(1);
    for (var n = 0; n < 50; n++) {
      c.setTool(rnd.nextBool() ? Tool.fill : Tool.x);
      tap(rnd.nextInt(p.cellCount));
    }
    while (c.canUndo) {
      c.undo();
    }
    expect(c.cells.every((x) => x == Cell.unknown), isTrue);
  });

  test('a stroke never overwrites other marks', () {
    c.setTool(Tool.x);
    tap(2); // X in the middle of row 0
    c.setTool(Tool.fill);
    c.beginStroke(0);
    c.extendStroke(0, 4); // drag across row 0
    c.endStroke();
    expect(c.cells.sublist(0, 5),
        [Cell.filled, Cell.filled, Cell.empty, Cell.filled, Cell.filled]);
  });

  test('stroke locks to the axis of the second cell', () {
    c.beginStroke(0);
    c.extendStroke(2, 0); // column 0
    c.extendStroke(2, 3); // drifting sideways stays in column 0
    c.endStroke();
    expect([for (var r = 0; r < 5; r++) c.cells[r * 5]].take(3), everyElement(Cell.filled));
    expect(c.cells[2 * 5 + 3], Cell.unknown);
  });

  test('second finger reverts the stroke', () {
    c.beginStroke(0);
    c.extendStroke(0, 3);
    c.cancelStroke();
    expect(c.cells.every((x) => x == Cell.unknown), isTrue);
    expect(c.canUndo, isFalse);
  });

  test('solving reports true and sets completedAt once', () {
    for (var i = 0; i < p.cellCount; i++) {
      if (!p.solution[i]) continue;
      c.beginStroke(i);
      final solved = c.endStroke();
      if (solved) {
        expect(c.complete(), isTrue);
        expect(c.complete(), isFalse, reason: 'completedAt is set once');
        return;
      }
    }
    fail('never solved');
  });
}
