import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/dash_path.dart';
import '../../../../../core/tree_layout/tree_curve.dart';
import '../../../../goals/data/models/goal_forest.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../tree_scene.dart';

/// The lines of the tree. Progress climbs each line from the parent's end.
class EdgesPainter extends CustomPainter {
  const EdgesPainter(this.scene, this.forest, this.palette);

  final TreeScene scene;
  final GoalForest forest;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    for (final node in scene.nodes) {
      final parent = node.parent;
      if (parent == null) continue;
      final line = TreeCurve.between(
        parent.rect,
        node.rect,
        scene.direction,
      ).toPath();
      final percent = forest.progressOf(node.id);
      final isStalled = forest.isInStalledBranch(node.id);

      if (!isStalled) canvas.drawPath(line, stroke(palette.border, 2));
      if (!isStalled && percent == 0) continue;

      final Path sap;
      if (isStalled) {
        sap = dashPath(line, dash: 5, gap: 9);
      } else {
        final metric = line.computeMetrics().first;
        sap = metric.extractPath(0, metric.length * percent / 100);
      }
      // An outline keeps pale colours visible against the page.
      final needsCasing = isStalled
          ? palette.warnEdge != palette.warn
          : palette.rim != palette.fill;
      if (needsCasing) {
        canvas.drawPath(
          sap,
          stroke(isStalled ? palette.warnEdge : palette.rim, 6.5),
        );
      }
      canvas.drawPath(sap, stroke(isStalled ? palette.warn : palette.fill, 4));
    }
  }

  @override
  bool shouldRepaint(EdgesPainter old) =>
      old.scene != scene || old.forest != forest || old.palette != palette;
}
