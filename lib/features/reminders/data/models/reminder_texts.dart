import 'planned_notification.dart';

/// The words of notifications, in the app's language.
class ReminderTexts {
  const ReminderTexts({
    required this.firstStep,
    required this.nextStepFor,
    required this.goneQuiet,
    required this.quotes,
    required this.kinds,
  });

  /// Shown for a goal that has no step to offer.
  final String firstStep;

  final String Function(String goalTitle) nextStepFor;

  /// A branch that has just reached the quiet limit.
  final String Function(String title) goneQuiet;

  final List<String> quotes;

  /// What the phone's settings call each kind of notification.
  final Map<NotificationKind, String> kinds;
}
