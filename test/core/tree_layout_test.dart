import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/tree_layout/tree_curve.dart';
import 'package:goal_tree/core/tree_layout/tree_layout.dart';
import 'package:goal_tree/core/tree_layout/tree_metrics.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/goals/data/models/goal_rules.dart';

final _now = DateTime(2027, 1, 20, 12);
final _forest = GoalForest(sampleNodes(_now), now: _now);

List<PlacedNode> _layout(
  String goalId, {
  required TreeDirection direction,
  required bool rightToLeft,
  Iterable<Object?> folded = const [],
}) => layoutTree(
  rootId: goalId,
  childrenOf: (id) => folded.contains(id)
      ? const []
      : [for (final child in _forest.childrenOf(id)) child.id],
  sizeOf: (id, depth) => TreeMetrics.cardSize(
    direction,
    isGoal: depth == 0,
    hasSteps: _forest.hasChildren(id),
    isStalled: _forest.isStalled(id),
  ),
  siblingGap: TreeMetrics.siblingGap(direction),
  levelGap: TreeMetrics.levelGap(direction),
  direction: direction,
  rightToLeft: rightToLeft,
);

void main() {
  test('places every card and curve where the design does', () {
    // Values computed by the design's own layout code.
    final design = jsonDecode(
      File('test/fixtures/design_tree.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    for (final want in (design['layouts'] as List).cast<Map>()) {
      final direction = want['across'] as bool
          ? TreeDirection.across
          : TreeDirection.down;
      final reason =
          '${want['root']} ${direction.name} rtl=${want['rtl']} '
          'folded=${want['folded']}';
      final placed = _layout(
        want['root'] as String,
        direction: direction,
        rightToLeft: want['rtl'] as bool,
        folded: want['folded'] as List,
      );

      final boxes = (want['boxes'] as List).cast<Map>();
      expect(
        placed.map((n) => n.id),
        boxes.map((b) => b['id']),
        reason: reason,
      );
      for (final (i, box) in boxes.indexed) {
        final rect = placed[i].rect;
        final actual = [rect.left, rect.top, rect.width, rect.height];
        for (final (j, key) in ['x', 'y', 'w', 'h'].indexed) {
          expect(
            actual[j],
            closeTo(box[key] as num, 0.01),
            reason: '$reason ${box['id']} $key',
          );
        }
      }

      final children = placed.where((n) => n.parent != null).toList();
      final curves = (want['curves'] as List).cast<List>();
      expect(children, hasLength(curves.length), reason: reason);
      for (final (i, numbers) in curves.indexed) {
        final curve = TreeCurve.between(
          children[i].parent!.rect,
          children[i].rect,
          direction,
        );
        final actual = [
          for (final p in [
            curve.start,
            curve.control1,
            curve.control2,
            curve.end,
          ]) ...[p.dx, p.dy],
        ];
        for (final (j, number) in numbers.indexed) {
          // The design rounds curve points to one decimal place.
          expect(actual[j], closeTo(number as num, 0.06), reason: reason);
        }
      }
    }
  });

  test('no two cards of a sample tree overlap', () {
    for (final goal in _forest.goals) {
      for (final direction in TreeDirection.values) {
        for (final rightToLeft in [false, true]) {
          final placed = _layout(
            goal.id,
            direction: direction,
            rightToLeft: rightToLeft,
          );

          for (final (i, a) in placed.indexed) {
            for (final b in placed.skip(i + 1)) {
              expect(
                a.rect.overlaps(b.rect),
                isFalse,
                reason: '${a.id} and ${b.id}, ${direction.name} $rightToLeft',
              );
            }
          }
        }
      }
    }
  });

  test('the first branch is on the right when reading right to left', () {
    double left(String id, {required bool rightToLeft}) => _layout(
      'usa',
      direction: TreeDirection.down,
      rightToLeft: rightToLeft,
    ).firstWhere((n) => n.id == id).rect.left;

    expect(
      left('prog', rightToLeft: false),
      lessThan(left('save', rightToLeft: false)),
    );
    expect(
      left('prog', rightToLeft: true),
      greaterThan(left('save', rightToLeft: true)),
    );
  });
}
