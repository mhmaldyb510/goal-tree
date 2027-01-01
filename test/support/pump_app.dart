import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_data_source.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_data_source.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

NodeMockDataSource sampleSource() =>
    NodeMockDataSource(nodes: sampleNodes(DateTime.now()));

/// Lets real asset loading finish, which the test clock cannot do by itself.
Future<void> loadAndSettle(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  await tester.runAsync(() async {
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

/// Starts the whole app on a phone-sized screen, in a fixed language so the
/// result does not depend on the machine's.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = AppLocales.english,
  NodeDataSource? nodes,
  NodeDataSource Function(String userId)? nodesFor,
  AuthDataSource? auth,
  SyncDataSource? sync,
  NotificationDataSource? notifications,
  MermaidFileDataSource? files,
  Map<String, Object> preferences = const {},
  Size size = const Size(360, 780),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(rootBundle.clear);
  SharedPreferences.setMockInitialValues(preferences);
  EasyLocalization.logger.enableBuildModes = [];

  final source = nodes ?? sampleSource();

  await loadAndSettle(tester, () async {
    await EasyLocalization.ensureInitialized();
    final stored = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      AppLocalization(
        startLocale: locale,
        child: GoalTreeApp(
          auth: auth ?? AuthMockDataSource.signedIn(),
          nodesFor: nodesFor ?? (_) => source,
          sync: sync ?? SyncMockDataSource(),
          appearance: AppearancePrefsDataSource(stored),
          language: LanguagePrefsDataSource(stored),
          region: RegionPrefsDataSource(stored),
          notifications: notifications ?? NotificationMockDataSource(),
          reminderPrefs: ReminderPrefsLocalDataSource(stored),
          files: files ?? MermaidFileMockDataSource(),
        ),
      ),
    );
  });
  // A busy machine can take longer to load the translations.
  for (var tries = 0; tries < 50; tries++) {
    if (find.byType(Navigator).evaluate().isNotEmpty) break;
    await loadAndSettle(tester, () async {});
  }
}

/// Opens a place in the app from the goals screen, as a tap on a link would.
Future<void> openPlace(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(GoalsHeader))).push(location);
  await tester.pumpAndSettle();
}

/// Signing in or out reaches the app through streams it has listened to since
/// [pumpApp], and those deliver only in real time.
Future<void> settleAccounts(WidgetTester tester) async {
  // Once for the event to arrive, and once for what it set off to finish.
  await loadAndSettle(tester, () async {});
  await loadAndSettle(tester, () async {});
}
