import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../theme.dart';

/// S7: completed mosaics in color.
class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  bool _logged = false;

  List<Mosaic> _complete(BuildContext context) {
    final scope = AppScope.of(context);
    return scope.catalog.mosaics
        .where((m) => m.pieces.every((p) => scope.progress[p.puzzle.id]?.completed ?? false))
        .toList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_logged) return;
    _logged = true;
    AppScope.of(context).analytics.albumView(_complete(context).length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mosaics = _complete(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.album)),
      body: mosaics.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.albumEmpty, textAlign: TextAlign.center),
              ),
            )
          : GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
              children: [
                for (final m in mosaics)
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => _FullPicture(mosaic: m)),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Center(child: _ColorPicture(mosaic: m))),
                      const SizedBox(height: 8),
                      Text(titleIn(m.title, context.lang),
                          style: Theme.of(context).textTheme.labelLarge),
                    ]),
                  ),
              ],
            ),
    );
  }
}

class _ColorPicture extends StatelessWidget {
  const _ColorPicture({required this.mosaic});
  final Mosaic mosaic;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: mosaic.width / mosaic.height,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(border: Border.all(color: BoardColors.of(context).lineMajor)),
          child: Image.asset(mosaic.colorAsset, fit: BoxFit.fill, filterQuality: FilterQuality.none),
        ),
      );
}

class _FullPicture extends StatelessWidget {
  const _FullPicture({required this.mosaic});
  final Mosaic mosaic;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(titleIn(mosaic.title, context.lang))),
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: _ColorPicture(mosaic: mosaic)),
        ),
      );
}
