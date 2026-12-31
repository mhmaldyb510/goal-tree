import 'dart:math';
import 'dart:ui';

import '../../../core/tree_layout/tree_layout.dart';
import '../../../core/tree_layout/tree_metrics.dart';
import '../../goals/data/models/goal_forest.dart';
import '../../goals/data/models/goal_rules.dart';

/// One goal's tree, laid out, with the space for the reason above it. Port of
/// the geometry in the design's `graph()`.
class TreeScene {
  factory TreeScene({
    required GoalForest forest,
    required String goalId,
    required Set<String> open,
    required TreeDirection direction,
    required bool rightToLeft,
  }) {
    final across = direction == TreeDirection.across;
    final nodes = layoutTree(
      rootId: goalId,
      // The goal is always open.
      childrenOf: (id) => id == goalId || open.contains(id)
          ? [for (final child in forest.childrenOf(id)) child.id]
          : const [],
      sizeOf: (id, depth) => TreeMetrics.cardSize(
        direction,
        isGoal: depth == 0,
        hasSteps: forest.hasChildren(id),
        isStalled: forest.isStalled(id),
      ),
      siblingGap: TreeMetrics.siblingGap(direction),
      levelGap: TreeMetrics.levelGap(direction),
      direction: direction,
      rightToLeft: rightToLeft,
    );

    final root = nodes.first.rect;
    final whyWidth = across ? 136.0 : 320.0;
    // Ends just above the goal. The text sits at the bottom of the box, which is
    // tall enough for its longest form.
    const whyHeight = 136.0;
    final why = Rect.fromLTWH(
      across
          ? (rightToLeft ? root.right - whyWidth : root.left)
          : root.center.dx - whyWidth / 2,
      root.top - 12 - whyHeight,
      whyWidth,
      whyHeight,
    );
    final rects = nodes.map((node) => node.rect);
    final bounds = Rect.fromLTRB(
      rects.map((r) => r.left).reduce(min),
      // Room kept for the reason when fitting the tree on screen.
      min(root.top - (across ? 114 : 60), rects.map((r) => r.top).reduce(min)),
      rects.map((r) => r.right).reduce(max),
      rects.map((r) => r.bottom + 14).reduce(max),
    );
    return TreeScene._(nodes, why, bounds, direction, rightToLeft);
  }

  const TreeScene._(
    this.nodes,
    this.why,
    this.bounds,
    this.direction,
    this.rightToLeft,
  );

  final List<PlacedNode> nodes;

  /// Where the goal's reason is written.
  final Rect why;
  final Rect bounds;
  final TreeDirection direction;
  final bool rightToLeft;

  PlacedNode? find(String id) {
    for (final node in nodes) {
      if (node.id == id) return node;
    }
    return null;
  }
}
