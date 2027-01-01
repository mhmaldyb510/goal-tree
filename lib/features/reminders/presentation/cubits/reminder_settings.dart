import '../../data/models/reminder_prefs.dart';

class ReminderSettings {
  const ReminderSettings({required this.prefs, this.allowed = true});

  final ReminderPrefs prefs;

  /// Whether the phone lets the app notify. Taken as yes until it answers.
  final bool allowed;

  /// Notifications reach the person only with both.
  bool get isOn => prefs.enabled && allowed;

  ReminderSettings copyWith({ReminderPrefs? prefs, bool? allowed}) =>
      ReminderSettings(
        prefs: prefs ?? this.prefs,
        allowed: allowed ?? this.allowed,
      );
}
