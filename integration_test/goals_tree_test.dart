import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/presentation/screens/goal_form_screen.dart';
import 'package:goal_tree/features/goals/presentation/screens/node_detail_screen.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/hero_goal_card.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/presentation/widgets/theme_toggle_button.dart';
import 'package:goal_tree/features/tree/presentation/screens/tree_screen.dart';
import 'package:goal_tree/features/tree/presentation/widgets/panel/tree_panel.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('goals and their tree, on a device', (tester) async {
    // Settings are kept in memory, so the installed app is left as it was.
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      AppLocalization(
        startLocale: AppLocales.english,
        child: GoalTreeApp(
          auth: AuthMockDataSource.signedIn(),
          nodesFor: (_) =>
              NodeMockDataSource(nodes: sampleNodes(DateTime.now())),
          sync: SyncMockDataSource(),
          appearance: AppearancePrefsDataSource(
            await SharedPreferences.getInstance(),
          ),
          language: LanguagePrefsDataSource(
            await SharedPreferences.getInstance(),
          ),
          region: RegionPrefsDataSource(await SharedPreferences.getInstance()),
          notifications: NotificationMockDataSource(),
          reminderPrefs: ReminderPrefsLocalDataSource(
            await SharedPreferences.getInstance(),
          ),
          files: MermaidFileMockDataSource(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder card(String id) => find.byKey(ValueKey('card $id'));
    Finder inPanel(Pattern text) => find.descendant(
      of: find.byType(TreePanel),
      matching: find.textContaining(text),
    );

    await shot('m3_01_goals');

    // A new goal, from the bar at the bottom.
    await tester.enterText(find.byType(TextField), 'Learn to sail');
    await tap(find.text('Add'));
    expect(find.byType(GoalFormScreen), findsOne);
    await shot('m3_02_new_goal');
    await tester.enterText(
      find.byType(TextField).at(1),
      'So that I can cross the bay',
    );
    await tap(find.text('Create goal'));
    expect(find.byType(TreeScreen), findsOne);

    await tap(inPanel('Add a sub-goal'));
    await tester.enterText(find.byType(TextField).first, 'Find a course');
    await shot('m3_03_add_step');
    await tap(find.text('Add step'));
    expect(inPanel('Find a course'), findsOne);
    await shot('m3_04_new_tree');

    // The sample goal: unfold, turn, zoom, drag.
    await tap(find.byTooltip('Back to goals'));
    await tap(find.byType(HeroGoalCard));
    await shot('m3_05_tree');
    await tap(find.byTooltip('Expand all branches'));
    await tap(find.byTooltip('Fit whole tree'));
    await shot('m3_06_tree_whole');
    await tap(find.byTooltip('Zoom in'));
    await tap(find.byTooltip('Zoom in'));
    await tester.drag(find.byType(TreeScreen), const Offset(-90, 60));
    await shot('m3_07_tree_zoomed');
    await tap(find.byTooltip('Collapse all branches'));
    await tap(find.byTooltip('Grow the tree sideways'));
    await shot('m3_08_tree_sideways');
    await tap(find.byTooltip('Grow the tree downwards'));
    await tap(find.textContaining('quiet branch'));
    await shot('m3_09_quiet_branch');

    // A step's details.
    await tap(find.byTooltip('Fit whole tree'));
    await tap(card('eng'));
    await tap(inPanel('Details'));
    expect(find.byType(NodeDetailScreen), findsOne);
    await shot('m3_10_details');
    await tap(find.text('Mark all steps as done'));
    await shot('m3_11_done_with_undo');
    await tap(find.text('Undo'));
    expect(find.text('Mark all steps as done'), findsOne);

    // Dark, then black.
    await tap(find.byTooltip('Tree'));
    await shot('m3_12_tree_from_details');
    await tap(find.byTooltip('Back to goals'));
    await tap(find.byType(ThemeToggleButton));
    await shot('m3_13_goals_dark');
    await tap(find.byType(HeroGoalCard));
    await shot('m3_14_tree_dark');
    await tap(find.byTooltip('Back to goals'));

    // The other tabs.
    await tap(find.text('Reminders'));
    await tap(find.text('Settings'));
    await shot('m3_14b_settings_tab');
    await tap(find.text('Goals'));

    // Arabic, right to left.
    await tester.element(find.byType(GoalsHeader)).setLocale(AppLocales.arabic);
    await tester.pumpAndSettle();
    await shot('m3_15_goals_arabic');
    await tap(find.byType(HeroGoalCard));
    await shot('m3_16_tree_arabic');
    await tap(find.byIcon(Icons.arrow_back_rounded));
  });
}
