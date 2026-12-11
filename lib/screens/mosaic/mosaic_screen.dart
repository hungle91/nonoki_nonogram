import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../theme.dart';
import '../navigation.dart';
import 'mosaic_picture.dart';

/// S2b: the picture split into pieces; solve them in any order.
class MosaicScreen extends StatelessWidget {
  const MosaicScreen({super.key, required this.mosaicId});

  final String mosaicId;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final mosaic = scope.catalog.mosaics.firstWhere((m) => m.id == mosaicId);
    return Scaffold(
      appBar: AppBar(title: Text(titleIn(mosaic.title, context.lang))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Expanded(
              child: Center(
                child: MosaicPicture(
                  mosaic: mosaic,
                  onPieceTap: (piece) => openPuzzle(context, piece.puzzle.id),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: scope.progress,
              builder: (context, _) {
                final done = mosaic.pieces
                    .where((p) => scope.progress[p.puzzle.id]?.completed ?? false)
                    .length;
                return Column(children: [
                  LinearProgressIndicator(value: done / mosaic.pieces.length, minHeight: 4),
                  const SizedBox(height: 8),
                  Text('$done / ${mosaic.pieces.length}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontFeatures: tabular)),
                ]);
              },
            ),
          ]),
        ),
      ),
    );
  }
}
