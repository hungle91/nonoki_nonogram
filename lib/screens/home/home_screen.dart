import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../album/album_screen.dart';
import '../library/library_screen.dart';
import '../navigation.dart';
import '../settings/settings_screen.dart';

/// S1.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final l10n = context.l10n;
    void push(Widget screen) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(actions: [
        IconButton(
          tooltip: l10n.album,
          icon: Icon(Icons.photo_library_outlined, semanticLabel: l10n.album),
          onPressed: () => push(const AlbumScreen()),
        ),
        IconButton(
          tooltip: l10n.settings,
          icon: Icon(Icons.settings_outlined, semanticLabel: l10n.settings),
          onPressed: () => push(const SettingsScreen()),
        ),
      ]),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([scope.progress, scope.purchase]),
          builder: (context, _) {
            final last = scope.progress.last;
            final showContinue = last != null &&
                scope.catalog.puzzle(last) != null &&
                !(scope.progress[last]?.completed ?? false) &&
                canOpen(context, last);
            final daily = scope.catalog.dailyId(DateTime.now());
            final buttons = <Widget>[
              if (showContinue)
                FilledButton(
                  onPressed: () => openPuzzle(context, last, isDaily: last == daily),
                  child: Text(l10n.continueLabel),
                ),
              _button(showContinue, l10n.dailyPuzzle,
                  () => openPuzzle(context, daily, isDaily: true)),
              OutlinedButton(
                onPressed: () => push(const LibraryScreen(initialTab: 0)),
                child: Text(l10n.mosaics),
              ),
              OutlinedButton(
                onPressed: () => push(const LibraryScreen(initialTab: 1)),
                child: Text(l10n.singlePuzzles),
              ),
            ];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 48),
                Text(l10n.appTitle,
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center),
                const SizedBox(height: 48),
                for (final b in buttons) ...[b, const SizedBox(height: 12)],
              ],
            );
          },
        ),
      ),
    );
  }

  /// At most one filled button per screen: Daily is primary only without Continue.
  Widget _button(bool secondary, String label, VoidCallback onPressed) => secondary
      ? OutlinedButton(onPressed: onPressed, child: Text(label))
      : FilledButton(onPressed: onPressed, child: Text(label));
}
