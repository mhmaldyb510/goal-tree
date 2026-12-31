import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/goals/data/datasources/node_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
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
  Map<String, Object> preferences = const {},
  Size size = const Size(360, 780),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(rootBundle.clear);
  SharedPreferences.setMockInitialValues(preferences);
  EasyLocalization.logger.enableBuildModes = [];

  await loadAndSettle(tester, () async {
    await EasyLocalization.ensureInitialized();
    final stored = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      AppLocalization(
        startLocale: locale,
        child: GoalTreeApp(
          nodes: nodes ?? sampleSource(),
          appearance: AppearancePrefsDataSource(stored),
        ),
      ),
    );
  });
}

/// Opens a place in the app from the goals screen, as a tap on a link would.
Future<void> openPlace(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(GoalsHeader))).push(location);
  await tester.pumpAndSettle();
}
