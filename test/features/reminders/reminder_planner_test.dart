import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/node_reminder.dart';
import 'package:goal_tree/features/reminders/data/models/planned_notification.dart';
import 'package:goal_tree/features/reminders/data/models/reminder_prefs.dart';
import 'package:goal_tree/features/reminders/data/models/reminder_texts.dart';
import 'package:goal_tree/features/reminders/data/repositories/reminder_planner.dart';

/// Friday 1 January 2027, noon.
final now = DateTime(2027, 1, 1, 12);

final texts = ReminderTexts(
  firstStep: 'Add your first step',
  nextStepFor: (goal) => 'Next for $goal',
  goneQuiet: (title) => '$title went quiet',
  quotes: const ['one', 'two'],
  kinds: const {
    NotificationKind.reminder: 'Reminders',
    NotificationKind.quiet: 'Quiet',
  },
);

GoalNode node(
  String id, {
  String? parent,
  int progress = 0,
  int quietFor = 0,
  NodeReminder? reminder,
  String why = '',
  bool paused = false,
}) {
  final last = DateTime(now.year, now.month, now.day - quietFor, 8);
  return GoalNode(
    id: id,
    title: id,
    parentId: parent,
    progress: progress,
    why: why,
    paused: paused,
    reminder: reminder,
    createdAt: DateTime(2026),
    lastActivityAt: last,
  );
}

List<PlannedNotification> plan(
  List<GoalNode> nodes, {
  ReminderPrefs prefs = const ReminderPrefs(),
}) => planNotifications(
  forest: GoalForest(nodes, now: now),
  prefs: prefs,
  texts: texts,
  now: now,
);

List<PlannedNotification> reminders(List<PlannedNotification> all) => [
  for (final item in all)
    if (item.kind == NotificationKind.reminder) item,
];

List<PlannedNotification> quiet(List<PlannedNotification> all) => [
  for (final item in all)
    if (item.kind == NotificationKind.quiet) item,
];

void main() {
  group('reminders', () {
    test('every day comes next at the chosen time', () {
      final later = reminders(
        plan([node('a', reminder: const NodeReminder(hour: 18, minute: 30))]),
      ).single;
      final earlier = reminders(
        plan([node('a', reminder: const NodeReminder(hour: 9))]),
      ).single;

      expect(later.at, DateTime(2027, 1, 1, 18, 30));
      expect(earlier.at, DateTime(2027, 1, 2, 9));
      expect(later.repeat, NotificationRepeat.daily);
    });

    test('weekdays are Monday to Friday, each once a week', () {
      final days = reminders(
        plan([
          node(
            'a',
            reminder: const NodeReminder(
              frequency: ReminderFrequency.weekdays,
              hour: 9,
            ),
          ),
        ]),
      );

      // Today is Friday and 9 has passed, so Friday's is next week.
      expect(days.map((d) => d.at.day), [4, 5, 6, 7, 8]);
      expect(days.map((d) => d.repeat).toSet(), {NotificationRepeat.weekly});
      expect(days.map((d) => d.id).toSet(), hasLength(5));
    });

    test('every Sunday comes on the next Sunday', () {
      final sunday = reminders(
        plan([
          node(
            'a',
            reminder: const NodeReminder(
              frequency: ReminderFrequency.everySunday,
            ),
          ),
        ]),
      ).single;

      expect(sunday.at, DateTime(2027, 1, 3, 9));
    });

    test('name the next step, then the goal, the reason and a quote', () {
      final all = reminders(
        plan([
          node('Move', why: 'For work'),
          node('done step', parent: 'Move', progress: 100),
          node('open step', parent: 'Move'),
        ]),
      ).single;

      expect(all.title, 'open step');
      expect(all.body, 'Next for Move\nFor work\none');

      final bare = reminders(
        plan(
          [node('Move', why: 'For work')],
          prefs: const ReminderPrefs(includeReason: false, includeQuote: false),
        ),
      ).single;
      expect(bare.title, 'Add your first step');
      expect(bare.body, 'Next for Move');
    });

    test('none for a goal that is off, finished or paused', () {
      final all = plan([
        node('off', reminder: const NodeReminder(enabled: false)),
        node('done', progress: 100),
        node('paused', paused: true),
      ]);

      expect(reminders(all), isEmpty);
    });

    test('none at all with notifications switched off', () {
      expect(
        plan([node('a')], prefs: const ReminderPrefs(enabled: false)),
        isEmpty,
      );
    });
  });

  group('quiet alert', () {
    test('comes the morning a branch has been quiet 14 days', () {
      final alert = quiet(plan([node('Move', quietFor: 4)])).single;

      expect(alert.at, DateTime(2027, 1, 11, quietAlertHour));
      expect(alert.title, 'Move went quiet');
      expect(alert.repeat, NotificationRepeat.once);
    });

    test('activity puts it off to 14 days after', () {
      final before = quiet(plan([node('Move', quietFor: 13)])).single;
      final after = quiet(plan([node('Move')])).single;

      expect(before.at, DateTime(2027, 1, 2, quietAlertHour));
      expect(after.at, DateTime(2027, 1, 15, quietAlertHour));
      // The same alert, moved, so the phone replaces it.
      expect(after.id, before.id);
    });

    test('activity deep in a branch counts for all of it', () {
      final alerts = quiet(
        plan([
          node('goal', quietFor: 10),
          node('branch', parent: 'goal', quietFor: 10),
          node('leaf', parent: 'branch', quietFor: 1),
        ]),
      );

      expect(alerts.map((a) => a.title), ['goal went quiet']);
      expect(alerts.single.at, DateTime(2027, 1, 14, quietAlertHour));
    });

    test('a branch that goes quiet first is pointed out on its own', () {
      final alerts = quiet(
        plan([
          node('goal'),
          node('old', parent: 'goal', quietFor: 10),
          node('new', parent: 'goal'),
        ]),
      );

      expect(alerts.map((a) => a.title), ['old went quiet', 'goal went quiet']);
    });

    test('none for what is already quiet, finished or switched off', () {
      expect(quiet(plan([node('a', quietFor: 30)])), isEmpty);
      expect(quiet(plan([node('a', progress: 100)])), isEmpty);
      expect(
        quiet(plan([node('a')], prefs: const ReminderPrefs(quietAlert: false))),
        isEmpty,
      );
    });
  });

  test('a number stays the same for the same name', () {
    expect(notificationId('quiet:a'), notificationId('quiet:a'));
    expect(notificationId('quiet:a'), isNot(notificationId('quiet:b')));
    expect(notificationId('quiet:a'), inInclusiveRange(0, 0x7FFFFFFF));
  });
}
