import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../data/progress_store.dart';
import '../../puzzle/puzzle.dart';
import '../../theme.dart';

/// A mosaic as a grid of pieces, or its color PNG once every piece is done
/// (design-system.md "Mosaic card and mosaic view").
class MosaicPicture extends StatelessWidget {
  const MosaicPicture({
    super.key,
    required this.mosaic,
    this.onPieceTap,
    this.droppingPieceId,
    this.showColor,
  });

  final Mosaic mosaic;
  final void Function(MosaicPiece piece)? onPieceTap;

  /// This piece plays the drop-into-picture animation.
  final String? droppingPieceId;

  /// Overrides "complete → color", for the Complete screen's delayed reveal.
  final bool? showColor;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final complete = mosaic.pieces.every((p) => progress[p.puzzle.id]?.completed ?? false);
        final color = showColor ?? complete;
        return AspectRatio(
          aspectRatio: mosaic.width / mosaic.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              border: Border.all(color: BoardColors.of(context).lineMajor),
            ),
            child: AnimatedSwitcher(
              duration: motion(context, Motion.slow),
              child: color
                  ? Image.asset(mosaic.colorAsset,
                      key: const ValueKey('color'),
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none)
                  : _pieces(context, progress),
            ),
          ),
        );
      },
    );
  }

  Widget _pieces(BuildContext context, ProgressStore progress) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return ColoredBox(
      key: const ValueKey('pieces'),
      color: outline,
      child: Column(children: [
        for (var r = 0; r < mosaic.pieceRows; r++)
          Expanded(
            child: Row(children: [
              for (var c = 0; c < mosaic.pieceCols; c++)
                Expanded(child: _tile(context, mosaic.pieces[r * mosaic.pieceCols + c], progress)),
            ]),
          ),
      ]),
    );
  }

  Widget _tile(BuildContext context, MosaicPiece piece, ProgressStore progress) {
    final entry = progress[piece.puzzle.id];
    final state = entry?.completed == true
        ? _PieceState.solved
        : entry?.cells != null
            ? _PieceState.inProgress
            : _PieceState.unsolved;
    Widget tile = Padding(
      padding: const EdgeInsets.all(0.5),
      child: CustomPaint(
        painter: PiecePainter(
          puzzle: piece.puzzle,
          solved: state == _PieceState.solved,
          inProgress: state == _PieceState.inProgress,
          scheme: Theme.of(context).colorScheme,
          board: BoardColors.of(context),
        ),
        child: const SizedBox.expand(),
      ),
    );
    if (piece.puzzle.id == droppingPieceId) {
      tile = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, Motion.pieceDrop),
        curve: Motion.enter,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, -80 * (1 - t)),
          child: Transform.scale(scale: 1 + 0.6 * (1 - t), child: child),
        ),
        child: tile,
      );
    }
    if (onPieceTap == null) return tile;
    return Semantics(
      button: true,
      label: '${piece.row + 1}, ${piece.col + 1}',
      child: GestureDetector(onTap: () => onPieceTap!(piece), child: tile),
    );
  }
}

enum _PieceState { unsolved, inProgress, solved }

/// One piece or single-puzzle thumbnail: solution pixels when solved,
/// a plain block otherwise. Never shows an unsolved silhouette.
class PiecePainter extends CustomPainter {
  PiecePainter({
    required this.puzzle,
    required this.solved,
    required this.scheme,
    required this.board,
    this.inProgress = false,
  });

  final Puzzle puzzle;
  final bool solved, inProgress;
  final ColorScheme scheme;
  final BoardColors board;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (!solved) {
      canvas.drawRect(rect, Paint()..color = scheme.surfaceContainerHighest);
      if (inProgress) {
        canvas.drawRect(
            rect.deflate(1),
            Paint()
              ..color = scheme.primary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2);
      }
      return;
    }
    canvas.drawRect(rect, Paint()..color = scheme.surfaceContainerLowest);
    final cw = size.width / puzzle.width, ch = size.height / puzzle.height;
    final fill = Paint()..color = board.cellFilled;
    for (var i = 0; i < puzzle.cellCount; i++) {
      if (puzzle.solution[i]) {
        final x = i % puzzle.width, y = i ~/ puzzle.width;
        canvas.drawRect(Rect.fromLTWH(x * cw, y * ch, cw + 0.3, ch + 0.3), fill);
      }
    }
  }

  @override
  bool shouldRepaint(PiecePainter old) =>
      old.solved != solved || old.inProgress != inProgress || old.scheme != scheme || old.puzzle != puzzle;
}
