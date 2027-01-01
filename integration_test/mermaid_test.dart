import 'package:easy_localization/easy_localization.dart' show tr;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/features/mermaid/presentation/widgets/export/export_preview.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:goal_tree/generated/locale_keys.g.dart';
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
    await tester.ensureVisible(finder);
    await pause(tester);
    await tester.tap(finder);
    await pause(tester);
  }

  Future<void> open(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(GoalsHeader))).push(location);
    await pause(tester);
  }

  Future<void> start(
    WidgetTester tester, {
    Locale locale = AppLocales.english,
    String theme = 'light',
  }) async {
    // The settings of the person whose phone this is stay as they are.
    SharedPreferences.setMockInitialValues({'appearance.theme': theme});
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      AppLocalization(
        key: UniqueKey(),
        startLocale: locale,
        child: GoalTreeApp(
          auth: AuthMockDataSource.signedIn(),
          nodesFor: (_) =>
              NodeMockDataSource(nodes: sampleNodes(DateTime.now())),
          sync: SyncMockDataSource(),
          appearance: AppearancePrefsDataSource(preferences),
          language: LanguagePrefsDataSource(preferences),
          region: RegionPrefsDataSource(preferences),
          notifications: NotificationMockDataSource(),
          reminderPrefs: ReminderPrefsLocalDataSource(preferences),
          files: MermaidFileMockDataSource(),
        ),
      ),
    );
    // Needed afresh in each test before a screenshot can be taken.
    await binding.convertFlutterSurfaceToImage();
    await pause(tester);
    await tester.pump(const Duration(seconds: 2));
  }

  /// Fills the box with the example and reads it.
  Future<void> readExample(WidgetTester tester) async {
    await open(tester, AppRoutes.import);
    await tap(tester, find.text(tr(LocaleKeys.use_an_example)));
    await tap(tester, find.text(tr(LocaleKeys.review)));
  }

  testWidgets('imports the example and exports it again', (tester) async {
    await start(tester);

    await open(tester, AppRoutes.import);
    await tap(tester, find.text('Use an example'));
    await shot(tester, 'm6_import_text');
    await tap(tester, find.text('Review'));
    await shot(tester, 'm6_review');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await shot(tester, 'm6_review_changes');

    await tap(tester, find.text('Import 2 goals'));
    await shot(tester, 'm6_imported');
    expect(find.text('Imported 2 goals'), findsOne);

    await tester.scrollUntilVisible(
      find.text('Open my own bakery').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('Open my own bakery').first);
    await shot(tester, 'm6_tree_panel');
    await tap(tester, find.text('Export'));
    await shot(tester, 'm6_export_one');
    final text = tester.widget<ExportPreview>(find.byType(ExportPreview)).text;
    expect(text, contains('Finish a pastry course'));
    expect(text, contains('progress=100'));

    await tap(tester, find.text('Copy text'));
    expect(find.text('Copied'), findsOne);
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    expect(clipboard!.text, text);
  });

  testWidgets('in the dark', (tester) async {
    await start(tester, theme: 'dark');
    await readExample(tester);
    await shot(tester, 'm6_review_dark');
    await tap(tester, find.text('Import 2 goals'));
    await open(tester, AppRoutes.export());
    await shot(tester, 'm6_export_dark');
  });

  testWidgets('in Arabic', (tester) async {
    await start(tester, locale: AppLocales.arabic);
    await open(tester, AppRoutes.import);
    await tap(tester, find.text(tr(LocaleKeys.use_an_example)));
    await shot(tester, 'm6_import_text_ar');
    await tap(tester, find.text(tr(LocaleKeys.review)));
    await shot(tester, 'm6_review_ar');
    await tester.binding.handlePopRoute();
    await pause(tester);
    await tester.binding.handlePopRoute();
    await pause(tester);

    await tap(tester, find.text('Move to the USA').first);
    await shot(tester, 'm6_tree_panel_ar');
    await tap(tester, find.text(tr(LocaleKeys.k_export)));
    await shot(tester, 'm6_export_ar');
  });
}
