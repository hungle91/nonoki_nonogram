import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// One method per event in mvp-spec.md section 6. No state of its own.
/// Built with null when Firebase is not configured: every call is then a no-op.
class Analytics {
  Analytics(this._fa);

  final FirebaseAnalytics? _fa;

  /// Initializes Firebase and routes uncaught errors to Crashlytics.
  /// Falls back to a no-op instance while google-services.json /
  /// GoogleService-Info.plist are not added yet.
  static Future<Analytics> init() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase not configured, analytics off: $e');
      return Analytics(null);
    }
    final crashlytics = FirebaseCrashlytics.instance;
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
    return Analytics(FirebaseAnalytics.instance);
  }

  /// The Settings "Share anonymous usage data" switch.
  Future<void> setEnabled(bool on) async {
    if (_fa == null) return;
    await _fa.setAnalyticsCollectionEnabled(on);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(on);
  }

  void _log(String name, [Map<String, Object>? params]) {
    if (_fa == null) return;
    unawaited(_fa.logEvent(name: name, parameters: params));
  }

  void puzzleStart(String id, String size, bool isDaily) => _log(
      'puzzle_start', {'puzzle_id': id, 'size': size, 'is_daily': isDaily ? 1 : 0});

  void puzzleComplete({
    required String id,
    required String size,
    required int seconds,
    required int hints,
    required int undos,
    required String mosaicId,
  }) =>
      _log('puzzle_complete', {
        'puzzle_id': id,
        'size': size,
        'seconds': seconds,
        'hints_used': hints,
        'undo_count': undos,
        'mosaic_id': mosaicId,
      });

  void mosaicComplete(String id, int pieces, int daysToComplete) => _log(
      'mosaic_complete',
      {'mosaic_id': id, 'pieces': pieces, 'days_to_complete': daysToComplete});

  void albumView(int mosaicsCompleted) =>
      _log('album_view', {'mosaics_completed': mosaicsCompleted});

  void themeChange(String theme) => _log('theme_change', {'theme': theme});

  void zoomUsed(String size) => _log('zoom_used', {'size': size});

  void hintUsed(String id) => _log('hint_used', {'puzzle_id': id});

  void lockedPuzzleTap(String id) => _log('locked_puzzle_tap', {'puzzle_id': id});

  /// [source] is `locked_puzzle` or `settings`.
  void paywallView(String source) => _log('paywall_view', {'source': source});

  void purchase(String productId, double price, String currency) => _log(
      'purchase', {'product_id': productId, 'price': price, 'currency': currency});

  void purchaseRestore() => _log('purchase_restore');

  void progressExport() => _log('progress_export');

  void progressImport() => _log('progress_import');
}
