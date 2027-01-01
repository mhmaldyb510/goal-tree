import '../models/reminder_prefs.dart';

/// Where the notification choices are remembered, on the phone.
abstract interface class ReminderPrefsDataSource {
  ReminderPrefs read();

  Future<void> save(ReminderPrefs prefs);

  /// Whether the phone's permission has been asked for already.
  bool get hasAskedPermission;

  Future<void> markPermissionAsked();
}
