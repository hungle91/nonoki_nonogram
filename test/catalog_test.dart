import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/data/catalog.dart';
import 'package:nonoki/puzzle/grid_solver.dart';

/// Build gate: every shipped puzzle and piece is line-solvable (system-design.md 6.4).
void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/puzzles/catalog.json').readAsStringSync()) as Map<String, dynamic>);

  test('every single puzzle is line-solvable', () {
    for (final s in catalog.singles) {
      expect(solveGrid(s.puzzle), SolveStatus.solved, reason: s.puzzle.id);
    }
  });

  test('every mosaic piece is line-solvable and has a color PNG', () {
    for (final m in catalog.mosaics) {
      expect(m.pieces.length, m.pieceRows * m.pieceCols, reason: m.id);
      expect(File(m.colorAsset).existsSync(), isTrue, reason: m.colorAsset);
      for (final p in m.pieces) {
        expect(solveGrid(p.puzzle), SolveStatus.solved, reason: p.puzzle.id);
      }
    }
  });
}
