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
import 'features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'features/settings/data/datasources/language_prefs_data_source.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      ),
    ),
  );
}
