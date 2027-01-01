import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_local_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/features/reminders/data/repositories/reminder_planner.dart';
import 'package:goal_tree/features/reminders/presentation/widgets/time_field.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pause(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await pause(tester);
    await binding.takeScreenshot(name);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await pause(tester);
    await tester.tap(finder);
    await pause(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await pause(tester);
  }

  Future<void> start(WidgetTester tester, Locale locale) async {
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      AppLocalization(
        startLocale: locale,
        child: GoalTreeApp(
          auth: AuthMockDataSource.signedIn(),
          nodesFor: (_) =>
              NodeMockDataSource(nodes: sampleNodes(DateTime.now())),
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
    await pause(tester);
    await tester.pump(const Duration(seconds: 2));
  }

  final plugin = FlutterLocalNotificationsPlugin();

  Future<Set<int>> waiting() async => {
    for (final item in await plugin.pendingNotificationRequests()) item.id,
  };

  testWidgets('settings and reminders, with the real notifications', (
    tester,
  ) async {
    // Settings are kept in memory, so the installed app is left as it was.
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await start(tester, AppLocales.english);
    await binding.convertFlutterSurfaceToImage();

    // One daily, five weekdays, and the quiet alerts.
    final first = await waiting();
    expect(first.length, greaterThan(6));
    expect(first, contains(notificationId('reminder:usa:0')));
    expect(first, contains(notificationId('quiet:save')));

    await tester.tap(find.text('Reminders').last);
    await shot(tester, 'm5_reminders_light');

    await tap(tester, find.widgetWithText(InkWell, 'Run a marathon').first);
    expect(await waiting(), hasLength(first.length - 5));

    await scrollTo(tester, find.byType(TimeField).first);
    await tester.tap(find.byType(TimeField).first);
    await shot(tester, 'm5_time_picker');
    await tester.tap(find.text('Cancel'));
    await pause(tester);

    await tester.tap(find.text('Settings').last);
    await shot(tester, 'm5_settings_light');
    await tap(tester, find.text('Black'));
    await tap(tester, find.bySemanticsLabel('Violet'));
    await shot(tester, 'm5_settings_black_violet');
    await tap(tester, find.bySemanticsLabel('Choose your own color'));
    await scrollTo(tester, find.text('Tree grows'));
    await shot(tester, 'm5_own_color');
    await scrollTo(tester, find.text('Reminder times'));
    await shot(tester, 'm5_settings_notifications');

    await tap(tester, find.text('Allow notifications'));
    expect(await waiting(), isEmpty);
    await shot(tester, 'm5_notifications_off');
  });

  testWidgets('the same in Arabic with Arabic digits', (tester) async {
    SharedPreferences.setMockInitialValues({
      'region.digits': 'arabic',
      'appearance.theme': 'dark',
    });
    await tester.pumpWidget(const SizedBox());
    await start(tester, AppLocales.arabic);
    await binding.convertFlutterSurfaceToImage();

    await tester.tap(find.text('التذكيرات').last);
    await shot(tester, 'm5_reminders_arabic');
    await tester.tap(find.text('الإعدادات').last);
    await shot(tester, 'm5_settings_arabic');
    await scrollTo(tester, find.text('١٢٣'));
    await shot(tester, 'm5_region_arabic');

    await plugin.cancelAll();
  });
}
