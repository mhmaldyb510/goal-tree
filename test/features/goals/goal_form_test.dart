import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/goals/presentation/screens/goal_form_screen.dart';
import 'package:goal_tree/features/goals/presentation/screens/goals_screen.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/hero_goal_card.dart';
import 'package:goal_tree/features/tree/presentation/screens/tree_screen.dart';
import 'package:goal_tree/features/tree/presentation/widgets/panel/tree_panel.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const _tall = Size(400, 1600);

Finder _inHero(String text) =>
    find.descendant(of: find.byType(HeroGoalCard), matching: find.text(text));

Finder _inPanel(String text) =>
    find.descendant(of: find.byType(TreePanel), matching: find.text(text));

void main() {
  testWidgets('a goal named on the goals screen is made and drawn', (
    tester,
  ) async {
    await pumpApp(tester, size: _tall);
    await tester.enterText(find.byType(TextField), 'Learn to sail');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalFormScreen), findsOne);
    expect(find.text('Learn to sail'), findsOne);

    await tester.tap(find.text('Create goal'));
    await tester.pumpAndSettle();

    expect(find.byType(TreeScreen), findsOne);
    expect(_inPanel('Learn to sail'), findsOne);
  });

  testWidgets('a goal needs a title', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.newGoal());

    await tester.tap(find.text('Create goal'));
    await tester.pumpAndSettle();

    expect(find.text('Give it a title first.'), findsOne);
    expect(find.byType(GoalFormScreen), findsOne);
  });

  testWidgets('editing changes the goal', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.editNode('usa'));

    await tester.enterText(find.byType(TextField).first, 'Move to Canada');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.byType(GoalsScreen), findsOne);
    expect(_inHero('Move to Canada'), findsOne);
    expect(find.text('Move to the USA'), findsNothing);
  });

  testWidgets('a deleted goal can be brought back', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.editNode('usa'));

    await tester.tap(find.text('Delete goal and all its steps'));
    await tester.pumpAndSettle();
    expect(find.text('Move to the USA'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(_inHero('Move to the USA'), findsOne);
  });
}
