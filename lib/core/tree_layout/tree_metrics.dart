import 'dart:ui';

import 'tree_layout.dart';

/// Card sizes and spacing on the tree screen, from the design.
abstract final class TreeMetrics {
  static Size cardSize(
    TreeDirection direction, {
    required bool isGoal,
    required bool hasSteps,
    required bool isStalled,
  }) {
    final across = direction == TreeDirection.across;
    if (isGoal) return across ? const Size(140, 108) : const Size(236, 82);

    // A quiet card has a second line saying so.
    final extra = isStalled ? 18.0 : 0.0;
    return across
        ? Size(152, (hasSteps ? 80 : 74) + extra)
        : Size(114, (hasSteps ? 104 : 92) + extra);
  }

  static double siblingGap(TreeDirection direction) =>
      direction == TreeDirection.across ? 24 : 9;

  static double levelGap(TreeDirection direction) =>
      direction == TreeDirection.across ? 38 : 64;
}
