import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/tree/presentation/widgets/panel/tree_panel.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const _wide = Size(900, 1400);

Finder _card(String id) => find.byKey(ValueKey('card $id'));
Finder _fold(String id) => find.byKey(ValueKey('fold $id'));
Finder _check(String id) => find.byKey(ValueKey('check $id'));

Finder _inPanel(Pattern text) => find.descendant(
  of: find.byType(TreePanel),
  matching: find.textContaining(text),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('draws the goal with its branches folded', (tester) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));

    expect(_card('usa'), findsOne);
    expect(_card('eng'), findsOne);
    expect(_card('speak'), findsNothing);

    await _tap(tester, _fold('eng'));
    expect(_card('speak'), findsOne);
    expect(_inPanel('Learn English'), findsOne);

    await _tap(tester, _fold('eng'));
    expect(_card('speak'), findsNothing);
  });

  testWidgets('opening on a step unfolds the way to it', (tester) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa', select: 'speak'));

    expect(_card('speak'), findsOne);
    expect(_inPanel('Practice speaking every day'), findsOne);
    expect(_inPanel('30% done'), findsOne);
  });

  testWidgets('steps are ticked on their card and from the panel', (
    tester,
  ) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa', select: 'speak'));

    await _tap(tester, _check('speak'));
    expect(_inPanel('Mark not done'), findsOne);
    await _tap(tester, find.text('Undo'));
    expect(_inPanel('Mark done'), findsOne);

    await _tap(tester, _inPanel('Mark done'));
    expect(_inPanel('Mark not done'), findsOne);
  });

  testWidgets('a step added from the panel is shown and picked', (
    tester,
  ) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));
    await _tap(tester, _inPanel('Add a sub-goal'));

    await tester.enterText(find.byType(TextField).first, 'Save the airfare');
    await _tap(tester, find.text('Add step'));

    expect(_inPanel('Save the airfare'), findsOne);
  });

  testWidgets('the toolbar turns the tree and opens every branch', (
    tester,
  ) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));
    final root = tester.getCenter(_card('usa'));
    final branch = tester.getCenter(_card('eng'));
    expect(branch.dy, greaterThan(root.dy));

    await _tap(tester, find.byTooltip('Grow the tree sideways'));
    expect(
      tester.getCenter(_card('eng')).dx,
      greaterThan(tester.getCenter(_card('usa')).dx),
    );

    await _tap(tester, find.byTooltip('Expand all branches'));
    expect(_card('speak'), findsOne);
    await _tap(tester, find.byTooltip('Collapse all branches'));
    expect(_card('speak'), findsNothing);
  });

  testWidgets('zooming and dragging move the tree', (tester) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));
    double width() => tester.getRect(_card('usa')).width;
    final before = width();

    await _tap(tester, find.byTooltip('Zoom in'));
    expect(width(), greaterThan(before));

    final from = tester.getCenter(_card('usa'));
    await tester.dragFrom(const Offset(30, 900), const Offset(80, 40));
    await tester.pumpAndSettle();
    final moved = tester.getCenter(_card('usa')) - from;
    // The first few pixels are spent telling a drag from a tap.
    expect(moved.dx, greaterThan(40));
    expect(moved.dy, greaterThan(15));

    await _tap(tester, find.byTooltip('Fit whole tree'));
    expect(width(), lessThanOrEqualTo(before + 0.01));
  });

  testWidgets('a card stays put when its branch is folded after a drag', (
    tester,
  ) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));
    await tester.dragFrom(const Offset(30, 900), const Offset(80, 40));
    await tester.pumpAndSettle();
    final before = tester.getCenter(_card('eng'));

    await _tap(tester, _fold('eng'));

    expect((tester.getCenter(_card('eng')) - before).distance, lessThan(0.5));
  });

  testWidgets('a deleted step leaves its place in view', (tester) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.editNode('speak'));

    await _tap(tester, find.text('Delete this step'));
    expect(_card('course'), findsOne);
    expect(_card('speak'), findsNothing);

    await _tap(tester, find.text('Undo'));
    expect(_card('speak'), findsOne);
  });

  testWidgets('the whole reason shows above the goal', (tester) async {
    await pumpApp(tester, size: _wide);
    await openPlace(tester, AppRoutes.tree('usa'));
    final reason = find.textContaining('To build things');

    for (final turn in [false, true]) {
      if (turn) await _tap(tester, find.byTooltip('Grow the tree sideways'));
      final text = tester.renderObject<RenderBox>(reason);
      expect(
        text.size.height,
        greaterThanOrEqualTo(text.getMaxIntrinsicHeight(text.size.width)),
      );
      expect(
        tester.getRect(reason).bottom,
        lessThan(tester.getRect(_card('usa')).top),
      );
    }
  });

  testWidgets('fits a small right-to-left phone', (tester) async {
    await pumpApp(
      tester,
      size: const Size(320, 640),
      locale: AppLocales.arabic,
    );
    await openPlace(tester, AppRoutes.tree('usa'));

    expect(_card('usa'), findsOne);
    expect(tester.takeException(), isNull);
  });
}
