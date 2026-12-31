import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_localization.dart';
import 'app/goal_tree_app.dart';
import 'features/goals/data/datasources/node_mock_data_source.dart';
import 'features/goals/data/datasources/node_sample_data.dart';
import 'features/settings/data/datasources/appearance_prefs_data_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    AppLocalization(
      child: GoalTreeApp(
        // Sample goals in memory until Firebase is set up (T14).
        nodes: NodeMockDataSource(nodes: sampleNodes(DateTime.now())),
        appearance: AppearancePrefsDataSource(preferences),
      ),
    ),
  );
}
