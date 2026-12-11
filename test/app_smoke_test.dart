import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nonoki/app.dart';
import 'package:nonoki/data/analytics.dart';
import 'package:nonoki/data/catalog.dart';
import 'package:nonoki/data/progress_store.dart';
import 'package:nonoki/data/purchase_store.dart';
import 'package:nonoki/data/settings_store.dart';
import 'package:nonoki/screens/board/board_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every screen builds and the main flow works with the shipped catalog.
void main() {
  testWidgets('home → library → board → settings → album', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final analytics = Analytics(null);
    final dir = Directory.systemTemp.createTempSync('nonoki');
    // Not deleted: a save started inside the fake-async test zone keeps the file open.
    final (prefs, progress) = (await tester.runAsync(() async => (
          await SharedPreferences.getInstance(),
          await ProgressStore.open(dir, analytics),
        )))!;
    final catalog = Catalog.fromJson(
        jsonDecode(File('assets/puzzles/catalog.json').readAsStringSync()) as Map<String, dynamic>);

    await tester.pumpWidget(AppScope(
      catalog: catalog,
      progress: progress,
      settings: SettingsStore(prefs, analytics),
      purchase: PurchaseStore(prefs, analytics),
      analytics: analytics,
      child: const NonokiApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Daily puzzle'), findsOneWidget);

    await tester.tap(find.text('Mosaics'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Vietnam'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
    await tester.tap(find.text('Single puzzles'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily puzzle'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hint'), findsOneWidget);
    final board = tester.getRect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is BoardPainter));
    await tester.tapAt(board.bottomRight - const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(progress[catalog.dailyId(DateTime.now())]?.cells, isNotNull);
    await tester.tap(find.byTooltip('Hint'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(find.text('Cài đặt'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop(); // pageBack() only knows English
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Album'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ghép xong'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1)); // let the 0.5 s save timer fire
  });
}
