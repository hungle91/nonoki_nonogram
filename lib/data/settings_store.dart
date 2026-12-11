import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics.dart';

/// Locale, theme and switches, kept in shared_preferences (system-design.md 7.2).
class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs, this._analytics);

  final SharedPreferences _prefs;
  final Analytics _analytics;

  /// `vi`, `en`, or null for the device language.
  String? get locale => _prefs.getString('locale');

  /// `light`, `dark`, `paper`, or null to follow the OS light/dark setting.
  String? get theme => _prefs.getString('theme');

  bool get sound => _prefs.getBool('sound') ?? true;
  bool get haptics => _prefs.getBool('haptics') ?? true;
  bool get effects => _prefs.getBool('effects') ?? true;
  bool get analytics => _prefs.getBool('analytics') ?? true;

  Future<void> setLocale(String code) => _set(() => _prefs.setString('locale', code));

  Future<void> setTheme(String value) async {
    await _set(() => _prefs.setString('theme', value));
    _analytics.themeChange(value);
  }

  Future<void> setSound(bool v) => _set(() => _prefs.setBool('sound', v));
  Future<void> setHaptics(bool v) => _set(() => _prefs.setBool('haptics', v));
  Future<void> setEffects(bool v) => _set(() => _prefs.setBool('effects', v));

  Future<void> setAnalytics(bool v) async {
    await _set(() => _prefs.setBool('analytics', v));
    await _analytics.setEnabled(v);
  }

  Future<void> _set(Future<bool> Function() write) async {
    await write();
    notifyListeners();
  }
}
