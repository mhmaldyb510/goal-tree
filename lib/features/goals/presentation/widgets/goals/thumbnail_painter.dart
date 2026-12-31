import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/dash_path.dart';
import '../../../../../core/tree_layout/thumbnail_layout.dart';
import '../../../../../core/tree_layout/tree_curve.dart';
import '../../../../../core/tree_layout/tree_layout.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';

class ThumbnailPainter extends CustomPainter {
  const ThumbnailPainter({
    required this.forest,
    required this.goalId,
    required this.palette,
    required this.textDirection,
    required this.dotRadius,
  });

  final GoalForest forest;
  final String goalId;
  final AppPalette palette;
  final TextDirection textDirection;
  final double dotRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final spots = thumbnailLayout(
      rootId: goalId,
      childrenOf: (id) => [for (final c in forest.childrenOf(id)) c.id],
      size: size,
      dotRadius: dotRadius,
      rightToLeft: textDirection == TextDirection.rtl,
    );
    final isSmall = dotRadius < 6;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    Paint fill(Color color) => Paint()..color = color;

    for (final MapEntry(key: id, value: spot) in spots.entries) {
      final parent = forest.node(id).parentId;
      if (id == goalId || parent == null) continue;
      final path = TreeCurve.between(
        spots[parent]! & Size.zero,
        spot & Size.zero,
        TreeDirection.down,
      ).toPath();
      if (forest.isDone(id)) {
        canvas
          ..drawPath(path, stroke(palette.rim, isSmall ? 4 : 5))
          ..drawPath(path, stroke(palette.fill, isSmall ? 2.2 : 3));
      } else if (forest.isInStalledBranch(id)) {
        final dash = isSmall ? 3.0 : 4.0;
        canvas.drawPath(
          dashPath(path, dash: dash, gap: dash),
          stroke(palette.warnEdge, isSmall ? 1.5 : 2),
        );
      } else {
        canvas.drawPath(path, stroke(palette.border, isSmall ? 1.5 : 2));
      }
    }

    final outline = isSmall ? 1.5 : 2.0;
    for (final MapEntry(key: id, value: spot) in spots.entries) {
      if (id == goalId) {
        canvas.drawCircle(spot, dotRadius * 1.7, fill(palette.dot));
        continue;
      }
      final (inner, edge) = forest.isDone(id)
          ? (palette.fill, palette.rim)
          : forest.isInStalledBranch(id)
          ? (palette.warn, palette.warnEdge)
          : (palette.surface, palette.border);
      canvas
        ..drawCircle(spot, dotRadius, fill(inner))
        ..drawCircle(spot, dotRadius, stroke(edge, outline));
    }
  }

  @override
  bool shouldRepaint(ThumbnailPainter old) =>
      old.forest != forest ||
      old.goalId != goalId ||
      old.palette != palette ||
      old.textDirection != textDirection;
}
