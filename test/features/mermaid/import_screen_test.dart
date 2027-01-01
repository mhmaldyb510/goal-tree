import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_data_source.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const _tall = Size(360, 1600);

const _plans = '''
graph TD
  a[Swim] --> b[Class]:::done
  a --> c[Lengths]
  d[Bake] --> e[Bread]
''';

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openImport(WidgetTester tester) =>
    openPlace(tester, AppRoutes.import);

Future<void> paste(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tap(tester, find.text('Review'));
}

Future<GoalForest> stored(NodeMockDataSource source) async =>
    GoalForest(await source.getNodes(), now: DateTime.now());

void main() {
  testWidgets('the example is read, imported and can be taken back', (
    tester,
  ) async {
    final source = NodeMockDataSource();
    await pumpApp(tester, nodes: source, size: _tall);
    await openImport(tester);

    await tap(tester, find.text('Use an example'));
    await tap(tester, find.text('Review'));

    expect(find.text('2 goals found'), findsOne);
    expect(find.text('Open my own bakery'), findsWidgets);
    expect(find.textContaining('under 2 separate headers'), findsOne);
    expect(find.text('Changed to fit a tree'), findsOne);

    await tap(tester, find.text('Import 2 goals'));

    expect(find.text('Imported 2 goals'), findsOne);
    expect(
      [for (final goal in (await stored(source)).goals) goal.title],
      ['Open my own bakery', 'Learn to swim'],
    );

    await tap(tester, find.text('Undo'));
    expect(await source.getNodes(), isEmpty);
  });

  testWidgets('goals can be left out and steps ticked first', (tester) async {
    final source = NodeMockDataSource();
    await pumpApp(tester, nodes: source, size: _tall);
    await openImport(tester);
    await paste(tester, _plans);

    expect(find.text('1 of 2 done, 50%'), findsOne);
    await tap(tester, find.text('Lengths'));
    expect(find.text('2 of 2 done, 100%'), findsOne);
    // The row of the second goal, above its list of steps.
    await tap(tester, find.text('Bake').first);
    expect(find.text('Bread'), findsNothing);

    await tap(tester, find.text('Import 1 goal'));

    final forest = await stored(source);
    final swim = forest.goals.single;
    expect(swim.title, 'Swim');
    expect(
      [for (final step in forest.childrenOf(swim.id)) step.progress],
      [100, 100],
    );
    // A single goal opens as a tree.
    expect(find.text('Imported “Swim”'), findsOne);
    expect(find.text('Add a sub-goal'), findsOne);
  });

  testWidgets('goals can be joined under one with a name', (tester) async {
    final source = NodeMockDataSource();
    await pumpApp(tester, nodes: source, size: _tall);
    await openImport(tester);
    await paste(tester, _plans);

    await tap(tester, find.text('Join as one'));
    await tap(tester, find.text('Import as one goal'));
    expect(find.text('Give the big goal a name first.'), findsOne);
    expect(await source.getNodes(), isEmpty);

    await tester.enterText(find.byType(TextFormField), 'This year');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Import as one goal'));

    final forest = await stored(source);
    expect(forest.goals.single.title, 'This year');
    expect(
      [for (final n in forest.childrenOf(forest.goals.single.id)) n.title],
      ['Swim', 'Bake'],
    );
  });

  testWidgets('leaving every goal out is refused', (tester) async {
    await pumpApp(tester, size: _tall);
    await openImport(tester);
    await paste(tester, _plans);

    await tap(tester, find.text('Swim').first);
    await tap(tester, find.text('Bake').first);
    await tap(tester, find.text('Choose a goal to import'));

    expect(find.text('Choose at least one goal to import.'), findsOne);
  });

  testWidgets('a chosen file is read, and back shows its text', (tester) async {
    final files = MermaidFileMockDataSource(
      file: const PickedTextFile(name: 'plans.mmd', text: _plans),
    );
    await pumpApp(tester, files: files, size: _tall);
    await openImport(tester);

    await tap(tester, find.text('Choose a .mmd file'));
    expect(find.textContaining('In plans.mmd'), findsOne);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Import a tree'), findsOne);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      _plans,
    );
  });

  testWidgets('says why a text or file cannot be imported', (tester) async {
    final files = MermaidFileMockDataSource(
      file: const PickedTextFile(name: 'huge.mmd'),
    );
    await pumpApp(tester, files: files, size: _tall);
    await openImport(tester);

    await tap(tester, find.text('Review'));
    expect(
      find.text('Paste some Mermaid text or choose a file first.'),
      findsOne,
    );

    await paste(tester, 'Dear diary');
    expect(find.textContaining('No chart found.'), findsOne);

    await paste(tester, 'pie\n  "a": 1');
    expect(find.textContaining('Skipped: pie chart.'), findsOne);

    await paste(
      tester,
      'graph TD\n${[for (var i = 1; i <= 400; i++) 'a --> n$i'].join('\n')}',
    );
    expect(find.textContaining('This file has 401 steps.'), findsOne);

    await tap(tester, find.text('Choose a .mmd file'));
    expect(find.textContaining('That file is too large.'), findsOne);

    files.error = Exception('unreadable');
    await tap(tester, find.text('Choose a .mmd file'));
    expect(find.textContaining('That file could not be opened.'), findsOne);
  });

  testWidgets('a new goal can be started from a file instead', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.newGoal());

    await tap(tester, find.text('Import a Mermaid file instead'));
    expect(find.text('Import a tree'), findsOne);

    await tap(tester, find.byTooltip('Cancel'));
    expect(find.text('New goal'), findsNothing);
    expect(find.text('Move to the USA'), findsWidgets);
  });
}
