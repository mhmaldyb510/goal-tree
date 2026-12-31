import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goal_row.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_empty.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/hero_goal_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

/// Tall enough for the whole list to be built.
const _tall = Size(360, 1600);

void main() {
  testWidgets('shows the first goal large and the others as rows', (
    tester,
  ) async {
    await pumpApp(tester, size: _tall);

    final hero = find.byType(HeroGoalCard);
    for (final text in [
      'Move to the USA',
      '5 of 13 done',
      '49%',
      '“Sort out the paperwork” quiet for 24 days',
    ]) {
      expect(find.descendant(of: hero, matching: find.text(text)), findsOne);
    }
    expect(find.byType(GoalRow), findsNWidgets(2));
    expect(find.text('Quiet for 31 days'), findsOne);
    expect(find.text('Up next'), findsOne);
    expect(find.text('Solve 50 practice problems'), findsOne);
    expect(find.text('Run three times a week for a month'), findsOne);
    expect(find.text('Scan the photo albums'), findsOne);
    expect(find.text('Drop by drop, a river is formed.'), findsOne);
    expect(find.text('Afghan proverb, for “Move to the USA”'), findsOne);
  });

  testWidgets('with one goal there are no rows', (tester) async {
    final onlyRun = sampleNodes(DateTime.now())
        .where((node) => ['run', 'base', 'r1', 'r2'].contains(node.id));
    await pumpApp(
      tester,
      size: _tall,
      nodes: NodeMockDataSource(nodes: onlyRun),
    );

    expect(find.byType(HeroGoalCard), findsOne);
    expect(find.byType(GoalRow), findsNothing);
  });

  testWidgets('with no goals it asks for the first one', (tester) async {
    await pumpApp(tester, size: _tall, nodes: NodeMockDataSource());

    expect(find.byType(GoalsEmpty), findsOne);
    expect(find.byType(HeroGoalCard), findsNothing);
    expect(find.text('Up next'), findsNothing);
    expect(find.text('Afghan proverb'), findsOne);
  });

  testWidgets('ticking a next step offers Undo', (tester) async {
    await pumpApp(tester, size: _tall);

    await tester.tap(
      find.bySemanticsLabel('Mark Solve 50 practice problems as done'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Done. One step closer.'), findsOne);
    expect(find.text('6 of 13 done'), findsOne);
    expect(find.text('Solve 50 practice problems'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 13 done'), findsOne);
    expect(find.text('Solve 50 practice problems'), findsOne);
  });

  testWidgets('a failed read can be tried again', (tester) async {
    final source = sampleSource()..error = StateError('offline');
    await pumpApp(tester, nodes: source);
    expect(find.text('Your goals could not be loaded.'), findsOne);

    source.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(HeroGoalCard), findsOne);
  });

  testWidgets('fits without overflow in Arabic on a small phone', (
    tester,
  ) async {
    await pumpApp(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 640),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
