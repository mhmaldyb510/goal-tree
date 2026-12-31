import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/core/widgets/app_shell.dart';
import 'package:goal_tree/core/widgets/app_tab_bar_item.dart';
import 'package:goal_tree/core/widgets/show_app_message.dart';
import 'package:goal_tree/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:goal_tree/features/settings/presentation/screens/settings_screen.dart';
import 'package:goal_tree/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shell: tabs, message bar, Arabic and dark', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    BuildContext context() => tester.element(find.byType(AppShell));
    Finder tab(int index) => find.byType(AppTabBarItem).at(index);

    await context().setLocale(AppLocales.english);
    await shot('1_goals_light');

    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersScreen), findsOneWidget);

    await tester.tap(tab(2));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    var undone = false;
    showAppMessage(context(), 'Step deleted', onUndo: () => undone = true);
    await shot('2_settings_message_light');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, isTrue);

    await context().setLocale(AppLocales.arabic);
    await tester.pumpAndSettle();
    expect(Directionality.of(context()), TextDirection.rtl);
    expect(
      tester.getCenter(tab(0)).dx,
      greaterThan(tester.getCenter(tab(2)).dx),
    );
    showAppMessage(context(), 'تم الحذف', isSuccess: true, onUndo: () {});
    await shot('3_settings_message_arabic');

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.tap(tab(0));
    await shot('4_goals_arabic_dark');

    tester.platformDispatcher.clearPlatformBrightnessTestValue();
    await context().deleteSaveLocale();
  });
}
