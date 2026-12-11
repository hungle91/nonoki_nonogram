import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../data/progress_store.dart';
import '../paywall/paywall_screen.dart';

/// S6.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = AppScope.of(context);
    final s = scope.settings;
    final brightness = MediaQuery.platformBrightnessOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListenableBuilder(
        listenable: Listenable.merge([s, scope.purchase]),
        builder: (context, _) => ListView(children: [
          _Section(
            title: l10n.language,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {context.lang},
              onSelectionChanged: (v) => s.setLocale(v.first),
            ),
          ),
          _Section(
            title: l10n.theme,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'light', label: Text(l10n.themeLight)),
                ButtonSegment(value: 'dark', label: Text(l10n.themeDark)),
                ButtonSegment(value: 'paper', label: Text(l10n.themePaper)),
              ],
              selected: {s.theme ?? (brightness == Brightness.dark ? 'dark' : 'light')},
              onSelectionChanged: (v) => s.setTheme(v.first),
            ),
          ),
          SwitchListTile(title: Text(l10n.sound), value: s.sound, onChanged: s.setSound),
          SwitchListTile(title: Text(l10n.haptics), value: s.haptics, onChanged: s.setHaptics),
          SwitchListTile(title: Text(l10n.effects), value: s.effects, onChanged: s.setEffects),
          SwitchListTile(title: Text(l10n.shareUsage), value: s.analytics, onChanged: s.setAnalytics),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: Text(l10n.exportProgress),
            onTap: () => _export(context),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.importProgress),
            onTap: () => _import(context),
          ),
          const Divider(),
          if (!scope.purchase.unlocked)
            ListTile(
              leading: const Icon(Icons.lock_open_outlined),
              title: Text(l10n.unlockEverything),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<bool>(builder: (_) => const PaywallScreen(source: 'settings')),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l10n.restorePurchases),
            onTap: scope.purchase.restore,
          ),
        ]),
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final file = await AppScope.of(context).progress.exportFile();
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  /// Bad file → error, current progress kept. Good file → confirm, then replace.
  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final progress = AppScope.of(context).progress;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FilePicker.pickFile();
    if (picked == null || !context.mounted) return;
    final String text;
    try {
      text = await picked.xFile.readAsString();
      ProgressStore.parse(text);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importFailed)));
      return;
    }
    if (!context.mounted) return;
    final scheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.importConfirmTitle),
        content: Text(l10n.importConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.importConfirmAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await progress.import(text);
    messenger.showSnackBar(SnackBar(content: Text(l10n.importDone)));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: child),
        ]),
      );
}
