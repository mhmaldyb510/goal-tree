import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/node_reminder.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_local_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app with one goal, reminded of three minutes after it is opened, to see
/// a reminder arrive on a device with the app closed. No account, no data.
///
/// `flutter build apk --release -t tool/main_reminder_check.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  final now = DateTime.now();
  final soon = now.add(const Duration(minutes: 3));
  final goal = GoalNode(
    id: 'check',
    title: 'Check the reminder',
    why: 'It should arrive at ${soon.hour}:${soon.minute}.',
    createdAt: now,
    lastActivityAt: now,
    reminder: NodeReminder(hour: soon.hour, minute: soon.minute),
  );

  runApp(
    AppLocalization(
      child: GoalTreeApp(
        auth: AuthMockDataSource.signedIn(),
        nodesFor: (_) => NodeMockDataSource(nodes: [goal]),
        sync: SyncMockDataSource(),
        appearance: AppearancePrefsDataSource(preferences),
        language: LanguagePrefsDataSource(preferences),
        region: RegionPrefsDataSource(preferences),
        notifications: NotificationLocalDataSource(),
        reminderPrefs: ReminderPrefsLocalDataSource(preferences),
        files: MermaidFileMockDataSource(),
      ),
    ),
  );
}
