import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_localization.dart';
import 'app/goal_tree_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(const AppLocalization(child: GoalTreeApp()));
}
