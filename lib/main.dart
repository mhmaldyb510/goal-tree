import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_localization.dart';
import 'app/goal_tree_app.dart';
import 'features/auth/data/datasources/auth_firebase_data_source.dart';
import 'features/goals/data/datasources/node_firestore_data_source.dart';
import 'features/goals/data/datasources/sync_firestore_data_source.dart';
import 'features/mermaid/data/datasources/mermaid_file_picker_data_source.dart';
import 'features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'features/settings/data/datasources/language_prefs_data_source.dart';
import 'features/settings/data/datasources/region_prefs_data_source.dart';
import 'features/reminders/data/datasources/notification_local_data_source.dart';
import 'features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'firebase_options.dart';

Future<void> main() => startGoalTree();

/// [connect] runs once Firebase is ready and before anything uses it, to point
/// it somewhere else, such as the local emulators.
Future<void> startGoalTree({Future<void> Function()? connect}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await connect?.call();
  final preferences = await SharedPreferences.getInstance();
  final firestore = FirebaseFirestore.instance;
  final sync = SyncFirestoreDataSource(firestore, preferences);
  await sync.restore();

  runApp(
    AppLocalization(
      child: GoalTreeApp(
        auth: AuthFirebaseDataSource(FirebaseAuth.instance),
        nodesFor: (userId) => NodeFirestoreDataSource(firestore, userId),
        sync: sync,
        appearance: AppearancePrefsDataSource(preferences),
        language: LanguagePrefsDataSource(preferences),
        region: RegionPrefsDataSource(preferences),
        notifications: NotificationLocalDataSource(),
        reminderPrefs: ReminderPrefsLocalDataSource(preferences),
        files: MermaidFilePickerDataSource(),
      ),
    ),
  );
}
