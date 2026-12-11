import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../puzzle/puzzle.dart';
import '../../theme.dart';

/// Board geometry at 1x zoom (design-system.md section 8.1).
class BoardGeometry {
  factory BoardGeometry(Puzzle p, Size available) {
    final rowSlots = max(1, p.rowClues.map((c) => c.length).fold(0, max));
    final colSlots = max(1, p.colClues.map((c) => c.length).fold(0, max));
    final cell = min(
      available.width / (p.width + rowSlots * _slot),
      available.height / (p.height + colSlots * _slot),
    ).floorToDouble();
    return BoardGeometry._(cell, rowSlots * _slot * cell, colSlots * _slot * cell, p);
  }
  BoardGeometry._(this.cell, this.stripW, this.stripH, Puzzle p)
      : size = Size(stripW + p.width * cell, stripH + p.height * cell);

  static const _slot = 0.7; // board.clueSlotRatio
  final double cell, stripW, stripH;
  final Size size;
}

/// Grid, cells, and the two clue strips pinned to the edges. The top strip
/// follows the grid's x offset and scale only, the left strip its y ones.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.puzzle,
    required this.cells,
    required this.geo,
    required this.scale,
    required this.offset,
    required this.hintLines,
    required this.hintOpacity,
    required this.colors,
    required this.scheme,
  });

  final Puzzle puzzle;
  final List<Cell> cells;
  final BoardGeometry geo;
  final double scale;
  final Offset offset;
  final List<LineRef> hintLines;
  final double hintOpacity;
  final BoardColors colors;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final s = geo.cell * scale;
    final stripW = geo.stripW * scale, stripH = geo.stripH * scale;
    final left = stripW + offset.dx, top = stripH + offset.dy;
    final w = puzzle.width * s, h = puzzle.height * s;
    final band = Paint()..color = scheme.primaryContainer.withValues(alpha: scheme.primaryContainer.a * hintOpacity);
    final edge = Paint()..color = scheme.primary.withValues(alpha: hintOpacity);

    canvas.drawRect(Offset.zero & size, Paint()..color = scheme.surface);

    // Grid.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(stripW, stripH, size.width, size.height));
    for (final l in hintLines) {
      canvas.drawRect(
          l.isRow
              ? Rect.fromLTWH(left, top + l.index * s, w, s)
              : Rect.fromLTWH(left + l.index * s, top, s, h),
          band);
    }
    final fill = Paint()..color = colors.cellFilled;
    final x = Paint()
      ..color = colors.cellX
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] == Cell.unknown) continue;
      final r = Rect.fromLTWH(left + (i % puzzle.width) * s, top + (i ~/ puzzle.width) * s, s, s);
      if (cells[i] == Cell.filled) {
        canvas.drawRect(r, fill);
      } else {
        final d = s * 0.3;
        canvas.drawLine(r.topLeft.translate(d, d), r.bottomRight.translate(-d, -d), x);
        canvas.drawLine(r.topRight.translate(-d, d), r.bottomLeft.translate(d, -d), x);
      }
    }
    final thin = Paint()
      ..color = colors.line
      ..strokeWidth = 1;
    final major = Paint()
      ..color = colors.lineMajor
      ..strokeWidth = 1.5;
    for (final pass in [false, true]) {
      for (var c = 0; c <= puzzle.width; c++) {
        final isMajor = c % 5 == 0 || c == puzzle.width;
        if (isMajor == pass) {
          canvas.drawLine(Offset(left + c * s, top), Offset(left + c * s, top + h), pass ? major : thin);
        }
      }
      for (var r = 0; r <= puzzle.height; r++) {
        final isMajor = r % 5 == 0 || r == puzzle.height;
        if (isMajor == pass) {
          canvas.drawLine(Offset(left, top + r * s), Offset(left + w, top + r * s), pass ? major : thin);
        }
      }
    }
    canvas.restore();

    final slot = 0.7 * s;
    final style = TextStyle(
      fontFamily: 'Inter',
      fontSize: 0.6 * s,
      fontWeight: FontWeight.w600,
      fontFeatures: tabular,
      color: colors.clue,
      height: 1,
    );

    // Column clues, bottom-aligned.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(stripW, 0, size.width, stripH));
    for (var c = 0; c < puzzle.width; c++) {
      final cx = left + c * s;
      if (hintLines.contains((isRow: false, index: c))) {
        canvas.drawRect(Rect.fromLTWH(cx, 0, s, stripH), band);
        canvas.drawRect(Rect.fromLTWH(cx, 0, s, 3), edge);
      }
      final clue = _labels(puzzle.colClues[c]);
      for (var i = 0; i < clue.length; i++) {
        final y = stripH - (clue.length - i) * slot;
        _text(canvas, clue[i], style, Rect.fromLTWH(cx, y, s, slot));
      }
    }
    canvas.restore();

    // Row clues, right-aligned.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, stripH, stripW, size.height));
    for (var r = 0; r < puzzle.height; r++) {
      final cy = top + r * s;
      if (hintLines.contains((isRow: true, index: r))) {
        canvas.drawRect(Rect.fromLTWH(0, cy, stripW, s), band);
        canvas.drawRect(Rect.fromLTWH(0, cy, 3, s), edge);
      }
      final clue = _labels(puzzle.rowClues[r]);
      for (var i = 0; i < clue.length; i++) {
        final x = stripW - (clue.length - i) * slot;
        _text(canvas, clue[i], style, Rect.fromLTWH(x, cy, slot, s));
      }
    }
    canvas.restore();
  }

  static List<String> _labels(List<int> clue) =>
      clue.isEmpty ? const ['0'] : [for (final n in clue) '$n'];

  void _text(Canvas canvas, String text, TextStyle style, Rect box) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, box.center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(BoardPainter old) => true;
}
