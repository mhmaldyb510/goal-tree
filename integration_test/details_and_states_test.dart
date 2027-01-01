import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/app/app_localization.dart';
import 'package:goal_tree/app/goal_tree_app.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/language_prefs_data_source.dart';
import 'package:goal_tree/features/settings/data/datasources/region_prefs_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/notification_mock_data_source.dart';
import 'package:goal_tree/features/reminders/data/datasources/reminder_prefs_local_data_source.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/goals/data/datasources/node_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/presentation/screens/node_detail_screen.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/features/settings/data/datasources/appearance_prefs_data_source.dart';
import 'package:goal_tree/features/settings/presentation/widgets/theme_toggle_button.dart';
import 'package:goal_tree/features/tree/presentation/widgets/panel/tree_panel.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> start(WidgetTester tester, NodeDataSource nodes) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      AppLocalization(
        startLocale: AppLocales.english,
        child: GoalTreeApp(
          auth: AuthMockDataSource.signedIn(),
          nodesFor: (_) => nodes,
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
  }

  NodeMockDataSource samples() =>
      NodeMockDataSource(nodes: sampleNodes(DateTime.now()));

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(GoalsHeader))).push(location);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  /// Scrolls the details until the finder is on screen.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      160,
      scrollable: find
          .descendant(
            of: find.byType(NodeDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every field of a step saves', (tester) async {
    await start(tester, samples());
    await open(tester, AppRoutes.node('speak'));

    await tester.drag(find.byType(Slider), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Mark as not done'), findsOne);

    await reveal(tester, find.text('Set a date'));
    await tap(tester, find.text('Set a date'));
    await shot(tester, 'm3_20_date_picker');
    await tap(tester, find.text('OK'));
    expect(find.text('Set a date'), findsNothing);

    await reveal(tester, find.text('Low'));
    await tap(tester, find.text('Low'));

    final notes = find.widgetWithText(TextField, 'Anything worth remembering');
    await reveal(tester, notes);
    await tester.enterText(notes, 'Ask Sam about the club');

    final link = find.widgetWithText(TextField, 'Paste a link');
    await reveal(tester, link);
    await tester.enterText(link, 'example.com/club');
    await reveal(tester, find.text('Add link'));
    await tap(tester, find.text('Add link'));
    await shot(tester, 'm3_21_details_filled');

    // Leave, and see that the parent moved and everything stayed.
    await back(tester);
    await open(tester, AppRoutes.node('eng'));
    expect(find.textContaining('2 of 4 done'), findsOne);
    await back(tester);
    await open(tester, AppRoutes.node('speak'));
    await reveal(tester, find.text('Ask Sam about the club'));
    await reveal(tester, find.text('example.com/club'));

    // Edit, then delete and undo.
    await tap(tester, find.byTooltip('Edit'));
    await tester.enterText(find.byType(TextField).first, 'Speak daily');
    await shot(tester, 'm3_22_edit_step');
    await tap(tester, find.text('Save changes'));
    await tester.scrollUntilVisible(
      find.text('Speak daily'),
      -200,
      scrollable: find
          .descendant(
            of: find.byType(NodeDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tap(tester, find.byTooltip('Edit'));
    await tap(tester, find.text('Delete this step'));
    expect(find.byType(TreePanel), findsOne);
    expect(find.byKey(const ValueKey('card speak')), findsNothing);
    await shot(tester, 'm3_23_deleted_with_undo');
    await tap(tester, find.text('Undo'));
    expect(find.byKey(const ValueKey('card speak')), findsOne);

    // Two fingers zoom the tree, no further than 1.6.
    Rect root() => tester.getRect(find.byKey(const ValueKey('card usa')));
    await tap(tester, find.byTooltip('Fit whole tree'));
    final before = root().width;
    final middle = tester.getCenter(find.byType(Scaffold).last);
    final left = await tester.startGesture(
      middle + const Offset(-30, 120),
      pointer: 7,
    );
    final right = await tester.startGesture(
      middle + const Offset(30, 120),
      pointer: 8,
    );
    for (var i = 0; i < 10; i++) {
      await left.moveBy(const Offset(-18, 0));
      await right.moveBy(const Offset(18, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await tester.pumpAndSettle();
    expect(root().width, greaterThan(before));
    expect(root().width, closeTo(236 * 1.6, 1));
    await shot(tester, 'm3_24_pinched');
  });

  testWidgets('form and details in dark and Arabic', (tester) async {
    await start(tester, samples());
    final quote = find.text('Drop by drop, a river is formed.');
    await tester.scrollUntilVisible(
      quote,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.byTooltip('Show another quote'));
    expect(quote, findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();

    await tap(tester, find.byType(ThemeToggleButton));
    await open(tester, AppRoutes.node('eng'));
    await shot(tester, 'm3_25_details_dark');
    await back(tester);
    await open(tester, AppRoutes.editNode('usa'));
    await shot(tester, 'm3_26_form_dark');
    await back(tester);

    await tester.element(find.byType(GoalsHeader)).setLocale(AppLocales.arabic);
    await tester.pumpAndSettle();
    await open(tester, AppRoutes.node('eng'));
    await shot(tester, 'm3_27_details_arabic');
    await back(tester);
    await open(tester, AppRoutes.editNode('usa'));
    await shot(tester, 'm3_28_form_arabic');
    await tap(tester, find.byIcon(Icons.calendar_today_outlined));
    await shot(tester, 'm3_29_date_picker_arabic');
  });

  testWidgets('with no goals', (tester) async {
    await start(tester, NodeMockDataSource());
    await shot(tester, 'm3_30_no_goals');
    await tap(tester, find.byType(ThemeToggleButton));
    await tester.element(find.byType(GoalsHeader)).setLocale(AppLocales.arabic);
    await shot(tester, 'm3_31_no_goals_arabic_dark');
  });

  testWidgets('with one goal', (tester) async {
    final onlyRun = sampleNodes(DateTime.now())
        .where((node) => ['run', 'base', 'r1', 'r2'].contains(node.id));
    await start(tester, NodeMockDataSource(nodes: onlyRun));
    await shot(tester, 'm3_32_one_goal');
  });
}
