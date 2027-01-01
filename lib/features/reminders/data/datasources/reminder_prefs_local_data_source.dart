import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder_prefs.dart';
import 'reminder_prefs_data_source.dart';

class ReminderPrefsLocalDataSource implements ReminderPrefsDataSource {
  const ReminderPrefsLocalDataSource(this._preferences);

  static const _enabled = 'reminders.enabled';
  static const _reason = 'reminders.includeReason';
  static const _quote = 'reminders.includeQuote';
  static const _quiet = 'reminders.quietAlert';
  static const _asked = 'reminders.askedPermission';

  final SharedPreferences _preferences;

  @override
  ReminderPrefs read() => ReminderPrefs(
    enabled: _preferences.getBool(_enabled) ?? true,
    includeReason: _preferences.getBool(_reason) ?? true,
    includeQuote: _preferences.getBool(_quote) ?? true,
    quietAlert: _preferences.getBool(_quiet) ?? true,
  );

  @override
  Future<void> save(ReminderPrefs prefs) async {
    await _preferences.setBool(_enabled, prefs.enabled);
    await _preferences.setBool(_reason, prefs.includeReason);
    await _preferences.setBool(_quote, prefs.includeQuote);
    await _preferences.setBool(_quiet, prefs.quietAlert);
  }

  @override
  bool get hasAskedPermission => _preferences.getBool(_asked) ?? false;

  @override
  Future<void> markPermissionAsked() => _preferences.setBool(_asked, true);
}
