import 'package:material_ui/material_ui.dart';

import 'data/analytics.dart';
import 'data/catalog.dart';
import 'data/progress_store.dart';
import 'data/purchase_store.dart';
import 'data/settings_store.dart';
import 'l10n/app_localizations.dart';
import 'screens/home/home_screen.dart';
import 'theme.dart';

/// The four long-lived objects plus [Analytics] (system-design.md section 8).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.catalog,
    required this.progress,
    required this.settings,
    required this.purchase,
    required this.analytics,
    required super.child,
  });

  final Catalog catalog;
  final ProgressStore progress;
  final SettingsStore settings;
  final PurchaseStore purchase;
  final Analytics analytics;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

/// [d], or zero when Effects is off or the OS asks for reduced motion.
Duration motion(BuildContext context, Duration d) =>
    AppScope.of(context).settings.effects && !MediaQuery.disableAnimationsOf(context)
        ? d
        : Duration.zero;

extension L10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

class NonokiApp extends StatefulWidget {
  const NonokiApp({super.key});

  @override
  State<NonokiApp> createState() => _NonokiAppState();
}

class _NonokiAppState extends State<NonokiApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: () => AppScope.of(context).progress.flush());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final theme = settings.theme;
        final effects = settings.effects;
        return MaterialApp(
          onGenerateTitle: (c) => c.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(theme ?? 'light', effects: effects),
          darkTheme: buildTheme(theme ?? 'dark', effects: effects),
          themeMode: theme == null ? ThemeMode.system : ThemeMode.light,
          locale: settings.locale == null ? null : Locale(settings.locale!),
          supportedLocales: AppLocalizations.supportedLocales,
          // material_ui's own delegates: the generated list still points at the
          // deprecated flutter_localizations ones, which miss vi for Material widgets.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const HomeScreen(),
        );
      },
    );
  }
}
