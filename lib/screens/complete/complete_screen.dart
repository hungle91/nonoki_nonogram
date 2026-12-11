import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../theme.dart';
import '../board/board_screen.dart';
import '../mosaic/mosaic_picture.dart';
import '../navigation.dart';

/// S4. Replaces the board route. No score, time, stars or praise text.
class CompleteScreen extends StatefulWidget {
  const CompleteScreen({super.key, required this.puzzleId, required this.firstCompletion});

  final String puzzleId;
  final bool firstCompletion;

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen> {
  bool _showColor = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final scope = AppScope.of(context);
    final mosaic = scope.catalog.mosaicOf(widget.puzzleId);
    if (mosaic == null || !_mosaicComplete(mosaic)) return;
    if (widget.firstCompletion) {
      final entries = [for (final p in mosaic.pieces) scope.progress[p.puzzle.id]!];
      final start = entries.map((e) => e.startedAt ?? e.completedAt!).reduce((a, b) => a.isBefore(b) ? a : b);
      final end = entries.map((e) => e.completedAt!).reduce((a, b) => a.isAfter(b) ? a : b);
      scope.analytics.mosaicComplete(mosaic.id, mosaic.pieces.length, end.difference(start).inDays);
    }
    // Black and white → color once the piece has dropped in.
    Future.delayed(motion(context, Motion.pieceDrop), () {
      if (mounted) setState(() => _showColor = true);
    });
  }

  bool _mosaicComplete(Mosaic m) {
    final progress = AppScope.of(context).progress;
    return m.pieces.every((p) => progress[p.puzzle.id]?.completed ?? false);
  }

  String? _next() {
    final scope = AppScope.of(context);
    final mosaic = scope.catalog.mosaicOf(widget.puzzleId);
    bool done(String id) => scope.progress[id]?.completed ?? false;
    if (mosaic != null) {
      final ids = mosaic.pieces.map((p) => p.puzzle.id).toList();
      final i = ids.indexOf(widget.puzzleId);
      return [...ids.skip(i + 1), ...ids.take(i)].where((id) => !done(id)).firstOrNull;
    }
    final ids = scope.catalog.singles.map((s) => s.puzzle.id).toList();
    return ids
        .skip(ids.indexOf(widget.puzzleId) + 1)
        .where((id) => !done(id) && canOpen(context, id))
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = AppScope.of(context);
    final mosaic = scope.catalog.mosaicOf(widget.puzzleId);
    final names = mosaic?.title ?? scope.catalog.titleOf(widget.puzzleId);
    final next = _next();
    final back = mosaic != null ? l10n.backToMosaic : l10n.backToLibrary;
    void goBack() => Navigator.pop(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Expanded(
              child: Center(
                child: mosaic != null
                    ? MosaicPicture(
                        mosaic: mosaic,
                        droppingPieceId: widget.puzzleId,
                        showColor: _showColor && _mosaicComplete(mosaic),
                      )
                    : _SinglePicture(puzzleId: widget.puzzleId),
              ),
            ),
            const SizedBox(height: 24),
            Text(names == null ? '' : titleIn(names, context.lang),
                style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            if (next != null)
              FilledButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(builder: (_) => BoardScreen(puzzleId: next)),
                ),
                child: Text(mosaic != null ? l10n.nextPiece : l10n.nextPuzzle),
              ),
            if (next != null)
              TextButton(onPressed: goBack, child: Text(back))
            else
              FilledButton(onPressed: goBack, child: Text(back)),
          ]),
        ),
      ),
    );
  }
}

class _SinglePicture extends StatelessWidget {
  const _SinglePicture({required this.puzzleId});
  final String puzzleId;

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).catalog.puzzle(puzzleId)!;
    return AspectRatio(
      aspectRatio: p.width / p.height,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: BoardColors.of(context).lineMajor)),
        child: CustomPaint(
          painter: PiecePainter(
            puzzle: p,
            solved: true,
            scheme: Theme.of(context).colorScheme,
            board: BoardColors.of(context),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
