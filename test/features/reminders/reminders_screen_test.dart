import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/presentation/cubits/goals_cubit.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/models/planned_notification.dart';
import 'package:goal_tree/features/reminders/presentation/widgets/preview_card.dart';
import 'package:goal_tree/features/reminders/presentation/widgets/time_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

const usa = 'Move to the USA';

Future<NotificationMockDataSource> openApp(
  WidgetTester tester, {
  NotificationMockDataSource? phone,
  AuthMockDataSource? auth,
  Map<String, Object> preferences = const {},
}) async {
  final notifications = phone ?? NotificationMockDataSource();
  await pumpApp(
    tester,
    notifications: notifications,
    auth: auth,
    preferences: preferences,
  );
  return notifications;
}

Future<void> openTab(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

List<PlannedNotification> reminders(NotificationMockDataSource phone) => [
  for (final item in phone.waiting)
    if (item.kind == NotificationKind.reminder) item,
];

PlannedNotification? quietAlert(
  NotificationMockDataSource phone,
  String branch,
) => phone.waiting
    .where((item) => item.title == '“$branch” quiet for 14 days')
    .firstOrNull;

DateTime daysFromNow(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, 10);
}

void main() {
  testWidgets('the goals are reminded of as soon as they are read', (
    tester,
  ) async {
    final phone = await openApp(tester);

    // One every day for the first goal, five weekdays for the second.
    expect(reminders(phone).length, 6);
    await openTab(tester, 'Reminders');
    final preview = find.byType(PreviewCard);
    expect(
      find.descendant(of: preview, matching: find.text('Every day at 8:00 AM')),
      findsOne,
    );
    expect(
      find.descendant(
        of: preview,
        matching: find.text('Next step for “$usa”'),
      ),
      findsOne,
    );
  });

  testWidgets('switching a goal off takes its reminder off the phone', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await openTab(tester, 'Reminders');

    await scrollAndTap(
      tester,
      find.widgetWithText(InkWell, 'Run a marathon').first,
    );

    expect(reminders(phone).length, 1);
  });

  testWidgets('how often and what is included change what is waiting', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await openTab(tester, 'Reminders');

    await scrollAndTap(tester, find.text('Every day').last);
    await tester.tap(find.text('Every Sunday').last);
    await tester.pumpAndSettle();
    final sunday = reminders(phone).first;
    expect(sunday.at.weekday, DateTime.sunday);
    expect(sunday.body, contains('sister'));

    await scrollAndTap(tester, find.text('My reason for the goal'));
    expect(reminders(phone).first.body, isNot(contains('sister')));
  });

  testWidgets('a picked time is where the reminder is planned', (tester) async {
    final phone = await openApp(tester);
    await openTab(tester, 'Reminders');

    await scrollAndTap(tester, find.byType(TimeField).first);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, '7');
    await tester.enterText(fields.last, '45');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final first = reminders(phone).first;
    expect((first.at.hour, first.at.minute), (7, 45));
    expect(find.text('Every day at 7:45 AM'), findsOne);
  });

  testWidgets('work on a branch puts its quiet alert off', (tester) async {
    final phone = await openApp(tester);
    const save = 'Save for the first six months';
    // Eight days quiet already.
    expect(quietAlert(phone, save)?.at, daysFromNow(6));

    await tester.runAsync(
      () => tester
          .element(find.byType(Scaffold).first)
          .read<GoalsCubit>()
          .setDone('s3', done: true),
    );
    await settleAccounts(tester);

    // Now as fresh as the goal itself, which speaks for it.
    expect(quietAlert(phone, save), isNull);
    expect(quietAlert(phone, usa)?.at, daysFromNow(14));
  });

  testWidgets('the master switch empties the phone and is remembered', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await openTab(tester, 'Settings');

    await scrollAndTap(tester, find.text('Allow notifications'));

    expect(phone.waiting, isEmpty);
    expect(find.textContaining('You won’t get reminders'), findsOne);
    final stored = await SharedPreferences.getInstance();
    expect(stored.getBool('reminders.enabled'), isFalse);
  });

  testWidgets('permission is asked once, when there is something to show', (
    tester,
  ) async {
    final phone = await openApp(
      tester,
      phone: NotificationMockDataSource(allowed: false),
    );

    expect(phone.requests, 1);
    expect(phone.waiting, isNotEmpty);
  });

  testWidgets('a phone that refuses is said so, with a way to try again', (
    tester,
  ) async {
    final phone = await openApp(
      tester,
      phone: NotificationMockDataSource(allowed: false, grants: false),
    );
    await openTab(tester, 'Reminders');
    expect(find.text('Notifications are off'), findsOne);

    await tester.tap(find.text('Turn on notifications'));
    await tester.pumpAndSettle();

    expect(phone.requests, 2);
    expect(find.textContaining('phone’s settings'), findsOne);
  });

  testWidgets('signing out leaves nothing waiting', (tester) async {
    final auth = AuthMockDataSource.signedIn();
    final phone = await openApp(tester, auth: auth);
    expect(phone.waiting, isNotEmpty);

    await tester.runAsync(auth.signOut);
    await settleAccounts(tester);

    expect(phone.waiting, isEmpty);
  });
}
