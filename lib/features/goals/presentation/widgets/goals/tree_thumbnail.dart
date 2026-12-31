import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../data/models/goal_forest.dart';
import 'thumbnail_painter.dart';

/// A goal's whole tree drawn small.
class TreeThumbnail extends StatelessWidget {
  const TreeThumbnail({
    super.key,
    required this.forest,
    required this.goalId,
    required this.size,
    required this.dotRadius,
  });

  final GoalForest forest;
  final String goalId;
  final Size size;
  final double dotRadius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: size,
      painter: ThumbnailPainter(
        forest: forest,
        goalId: goalId,
        dotRadius: dotRadius,
        palette: Theme.of(context).extension<AppPalette>()!,
        textDirection: Directionality.of(context),
      ),
    );
  }
}
