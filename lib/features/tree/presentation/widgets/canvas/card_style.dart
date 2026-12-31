import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';

/// How a card looks, which tells its state at a glance.
class CardStyle {
  factory CardStyle(
    AppPalette p, {
    required bool isGoal,
    required bool hasSteps,
    required bool isDone,
    required bool isStalled,
    required bool isInStalledBranch,
  }) {
    final radius = isGoal || hasSteps ? 16.0 : 12.0;
    if (isGoal) {
      return CardStyle._(p.root, p.onRoot, p.rootLine, 1, radius);
    }
    if (isStalled) {
      return CardStyle._(p.warn, p.navy, p.warnEdge, 1, radius);
    }
    return CardStyle._(
      isDone ? p.sheet : p.surface,
      isDone ? p.muted : p.ink,
      isInStalledBranch ? p.border : p.line,
      isInStalledBranch ? 1.5 : 1,
      radius,
      isDashed: isInStalledBranch,
    );
  }

  const CardStyle._(
    this.background,
    this.foreground,
    this.border,
    this.borderWidth,
    this.radius, {
    this.isDashed = false,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final double borderWidth;
  final double radius;
  final bool isDashed;
}
