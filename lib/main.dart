import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/analytics.dart';
import 'data/catalog.dart';
import 'data/progress_store.dart';
import 'data/purchase_store.dart';
import 'data/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        ['Inter'], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
  });
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final analytics = await Analytics.init();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsStore(prefs, analytics);
  await analytics.setEnabled(settings.analytics);
  final catalog = await Catalog.load(rootBundle);
  final progress = await ProgressStore.open(await getApplicationDocumentsDirectory(), analytics);
  final purchase = PurchaseStore(prefs, analytics);
  purchase.init(); // not awaited: the store may be slow or offline
  runApp(AppScope(
    catalog: catalog,
    progress: progress,
    settings: settings,
    purchase: purchase,
    analytics: analytics,
    child: const NonokiApp(),
  ));
}
