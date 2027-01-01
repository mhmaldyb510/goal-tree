import '../../../goals/data/models/goal_forest.dart';
import '../../../goals/data/models/goal_node.dart';
import '../../../goals/data/models/goal_rules.dart';
import '../../../goals/data/models/node_reminder.dart';
import '../models/planned_notification.dart';
import '../models/reminder_prefs.dart';
import '../models/reminder_texts.dart';

/// The hour a quiet branch is pointed out.
const quietAlertHour = 10;

/// Phones keep only so many waiting notifications; iOS the fewest.
const _mostWaiting = 60;

/// Goals that are to be reminded of: switched on, unfinished, not paused.
List<GoalNode> remindedGoals(GoalForest forest) => [
  for (final goal in forest.goals)
    if ((goal.reminder ?? const NodeReminder()).enabled &&
        !forest.isDone(goal.id) &&
        !forest.isPaused(goal.id))
      goal,
];

/// What the reminder of a goal says.
({String step, String goal, String why, String quote}) reminderContent(
  GoalForest forest,
  GoalNode goal,
  ReminderPrefs prefs,
  ReminderTexts texts,
) => (
  step: forest.nextStepOf(goal.id)?.title ?? texts.firstStep,
  goal: texts.nextStepFor(goal.title),
  why: prefs.includeReason ? goal.why : '',
  quote: prefs.includeQuote && texts.quotes.isNotEmpty
      ? texts.quotes[forest.goals.indexWhere((g) => g.id == goal.id) %
            texts.quotes.length]
      : '',
);

/// Everything that should be waiting to be shown, as things stand at [now].
List<PlannedNotification> planNotifications({
  required GoalForest forest,
  required ReminderPrefs prefs,
  required ReminderTexts texts,
  required DateTime now,
}) {
  if (!prefs.enabled) return const [];
  return [
    for (final goal in remindedGoals(forest))
      ..._reminders(forest, goal, prefs, texts, now),
    if (prefs.quietAlert) ..._quietAlerts(forest, texts, now),
  ].take(_mostWaiting).toList();
}

Iterable<PlannedNotification> _reminders(
  GoalForest forest,
  GoalNode goal,
  ReminderPrefs prefs,
  ReminderTexts texts,
  DateTime now,
) {
  final reminder = goal.reminder ?? const NodeReminder();
  final content = reminderContent(forest, goal, prefs, texts);
  final body = [
    content.goal,
    content.why,
    content.quote,
  ].where((line) => line.isNotEmpty).join('\n');

  PlannedNotification at(NotificationRepeat repeat, [int? weekday]) =>
      PlannedNotification(
        id: notificationId('reminder:${goal.id}:${weekday ?? 0}'),
        kind: NotificationKind.reminder,
        title: content.step,
        body: body,
        at: _next(now, reminder.hour, reminder.minute, weekday),
        repeat: repeat,
      );

  return switch (reminder.frequency) {
    ReminderFrequency.everyDay => [at(NotificationRepeat.daily)],
    ReminderFrequency.weekdays => [
      for (var day = DateTime.monday; day <= DateTime.friday; day++)
        at(NotificationRepeat.weekly, day),
    ],
    ReminderFrequency.everySunday => [
      at(NotificationRepeat.weekly, DateTime.sunday),
    ],
  };
}

/// One alert for each branch, on the day it will have been quiet long enough.
List<PlannedNotification> _quietAlerts(
  GoalForest forest,
  ReminderTexts texts,
  DateTime now,
) {
  DateTime alertTime(String id) {
    final latest = forest
        .branchOf(id)
        .map((node) => node.lastActivityAt)
        .reduce((a, b) => a.isAfter(b) ? a : b)
        .toLocal();
    return DateTime(
      latest.year,
      latest.month,
      latest.day + stallDays,
      quietAlertHour,
    );
  }

  final alerts = <PlannedNotification>[];
  for (final goal in forest.goals) {
    for (final node in forest.branchOf(goal.id)) {
      if (!forest.canGoQuiet(node.id)) continue;
      final at = alertTime(node.id);
      if (!at.isAfter(now)) continue;
      // A branch above that goes quiet the same morning speaks for this one.
      final covered = forest
          .lineageOf(node.id)
          .skip(1)
          .any((parent) => alertTime(parent.id) == at);
      if (covered) continue;

      final step =
          forest.nextStepOf(node.id)?.title ??
          (node.isGoal ? texts.firstStep : node.title);
      alerts.add(
        PlannedNotification(
          id: notificationId('quiet:${node.id}'),
          kind: NotificationKind.quiet,
          title: texts.goneQuiet(node.title),
          body: '$step\n${texts.nextStepFor(goal.title)}',
          at: at,
          repeat: NotificationRepeat.once,
        ),
      );
    }
  }
  return alerts..sort((a, b) => a.at.compareTo(b.at));
}

/// The next time the clock shows [hour] and [minute], on [weekday] if given.
DateTime _next(DateTime now, int hour, int minute, [int? weekday]) {
  var day = DateTime(now.year, now.month, now.day, hour, minute);
  while (!day.isAfter(now) || (weekday != null && day.weekday != weekday)) {
    // Built from the date, so the clock time holds across a clock change.
    day = DateTime(day.year, day.month, day.day + 1, hour, minute);
  }
  return day;
}

/// A number for [key] that stays the same between runs (FNV-1a).
int notificationId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
  }
  return hash & 0x7FFFFFFF;
}
