import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(rootBundle.clear);
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];

  await loadAndSettle(tester, () async {
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      AppLocalization(startLocale: locale, child: const GoalTreeApp()),
    );
  });
}
