import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../theme.dart';
import '../mosaic/mosaic_picture.dart';
import '../navigation.dart';

/// S2: two tabs, mosaics and single puzzles. Locked items show a lock.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = AppScope.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.library),
          bottom: TabBar(tabs: [Tab(text: l10n.mosaics), Tab(text: l10n.singlePuzzles)]),
        ),
        body: ListenableBuilder(
          listenable: Listenable.merge([scope.progress, scope.purchase]),
          builder: (context, _) => const TabBarView(children: [_MosaicsTab(), _SinglesTab()]),
        ),
      ),
    );
  }
}

class _MosaicsTab extends StatelessWidget {
  const _MosaicsTab();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final mosaics = scope.catalog.mosaics;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: mosaics.length,
      itemBuilder: (context, i) {
        final m = mosaics[i];
        final done = m.pieces.where((p) => scope.progress[p.puzzle.id]?.completed ?? false).length;
        return _LockableCard(
          locked: !canOpen(context, m.id),
          onTap: () => openMosaic(context, m.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Center(child: MosaicPicture(mosaic: m))),
              const SizedBox(height: 8),
              Text(titleIn(m.title, context.lang),
                  style: Theme.of(context).textTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text('$done / ${m.pieces.length}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontFeatures: tabular)),
            ],
          ),
        );
      },
    );
  }
}

class _SinglesTab extends StatelessWidget {
  const _SinglesTab();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final bySize = <String, List<SingleEntry>>{};
    for (final s in scope.catalog.singles) {
      bySize.putIfAbsent('${s.puzzle.width}×${s.puzzle.height}', () => []).add(s);
    }
    final sizes = bySize.keys.toList()
      ..sort((a, b) => int.parse(a.split('×').first).compareTo(int.parse(b.split('×').first)));
    return CustomScrollView(slivers: [
      for (final size in sizes) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Text(size, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.count(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [for (final s in bySize[size]!) _PuzzleCard(entry: s, sizeLabel: size)],
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
    ]);
  }
}

class _PuzzleCard extends StatelessWidget {
  const _PuzzleCard({required this.entry, required this.sizeLabel});

  final SingleEntry entry;
  final String sizeLabel;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = entry.puzzle;
    final progress = scope.progress[p.id];
    final cells = progress?.cells;
    final Widget body;
    if (progress?.completed ?? false) {
      body = CustomPaint(
        painter: PiecePainter(
          puzzle: p,
          solved: true,
          scheme: Theme.of(context).colorScheme,
          board: BoardColors.of(context),
        ),
        child: const SizedBox.expand(),
      );
    } else {
      final marked = cells == null ? 0 : cells.split('').where((c) => c != '0').length;
      body = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(sizeLabel, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (cells != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(value: marked / p.cellCount, minHeight: 4),
          ),
      ]);
    }
    return _LockableCard(
      locked: !canOpen(context, p.id),
      onTap: () => openPuzzle(context, p.id),
      semanticLabel: titleIn(entry.title, context.lang),
      child: body,
    );
  }
}

/// Card with a lock icon in the top-right corner when locked; never dimmed.
class _LockableCard extends StatelessWidget {
  const _LockableCard({
    required this.locked,
    required this.onTap,
    required this.child,
    this.semanticLabel,
  });

  final bool locked;
  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(children: [
            Padding(padding: const EdgeInsets.all(12), child: child),
            if (locked)
              Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.lock_outline,
                    size: 24,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    semanticLabel: context.l10n.locked),
              ),
          ]),
        ),
      ),
    );
  }
}
