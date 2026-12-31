import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/theme/app_palette.dart';
import 'package:goal_tree/core/utils/app_colors.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/app/app_shell.dart';
import 'package:goal_tree/core/widgets/app_tab_bar_item.dart';
import 'package:goal_tree/core/widgets/brand_mark.dart';
import 'package:goal_tree/features/goals/presentation/screens/goals_screen.dart';
import 'package:goal_tree/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:goal_tree/features/settings/presentation/screens/settings_screen.dart';
import 'package:goal_tree/features/settings/presentation/widgets/theme_toggle_button.dart';
import 'package:goal_tree/generated/locale_keys.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/pump_app.dart';

Finder _tab(int index) => find.byType(AppTabBarItem).at(index);

void main() {
  testWidgets('opens on Goals with three tabs', (tester) async {
    await pumpApp(tester);

    expect(find.byType(GoalsScreen), findsOneWidget);
    expect(find.byType(AppTabBarItem), findsNWidgets(3));
    expect(find.text('Goals'), findsNWidgets(2)); // title and tab
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('each tab shows its screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(_tab(1));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.byType(GoalsScreen), findsNothing);

    await tester.tap(_tab(2));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('switching to Arabic mirrors the layout', (tester) async {
    await pumpApp(tester);
    expect(
      tester.getCenter(_tab(0)).dx,
      lessThan(tester.getCenter(_tab(2)).dx),
    );
    expect(tester.getTopLeft(find.byType(BrandMark)).dx, 20);

    final context = tester.element(find.byType(AppShell));
    await loadAndSettle(tester, () => context.setLocale(AppLocales.arabic));

    expect(
      tester.getCenter(_tab(0)).dx,
      greaterThan(tester.getCenter(_tab(2)).dx),
    );
    expect(tester.getTopRight(find.byType(BrandMark)).dx, 360 - 20);
    expect(find.text('الأهداف'), findsNWidgets(2));
    expect(find.text('Goals'), findsNothing);
  });

  testWidgets('Arabic counts use their own plural forms', (tester) async {
    await pumpApp(tester, locale: AppLocales.arabic);
    final context = tester.element(find.byType(AppShell));
    String quiet(int days) =>
        context.plural(LocaleKeys.quiet_for_n_days, days, name: 'n');

    expect(quiet(1), 'متوقف منذ يوم واحد');
    expect(quiet(2), 'متوقف منذ يومين');
    expect(quiet(3), 'متوقف منذ 3 أيام');
    expect(quiet(11), 'متوقف منذ 11 يومًا');
    expect(quiet(100), 'متوقف منذ 100 يوم');
  });

  Color background(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AppShell))).scaffoldBackgroundColor;
  Color paletteBg(PaletteMode mode) =>
      AppPalette.fromSeed(AppColors.brand, mode).bg;

  testWidgets('starts light, even on a dark phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);

    expect(background(tester), paletteBg(PaletteMode.light));
  });

  testWidgets('the header button switches theme and it is remembered', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();

    final dark = AppPalette.fromSeed(AppColors.brand, PaletteMode.dark);
    expect(background(tester), dark.bg);
    final bars = SystemChrome.latestStyle!;
    expect(bars.statusBarColor, const Color(AppColors.transparent));
    expect(bars.statusBarIconBrightness, Brightness.light);
    expect(bars.systemNavigationBarColor, dark.surface);
    final stored = await SharedPreferences.getInstance();
    expect(stored.getString('appearance.theme'), 'dark');

    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();
    expect(background(tester), paletteBg(PaletteMode.light));
  });

  testWidgets('Auto follows the phone, with the last dark theme', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(
      tester,
      preferences: {
        'appearance.theme': 'auto',
        'appearance.lastDarkTheme': 'black',
      },
    );

    expect(background(tester), paletteBg(PaletteMode.black));
  });
}
