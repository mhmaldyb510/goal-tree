import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../tree_scene.dart';
import '../../tree_view.dart';
import 'mini_map_painter.dart';

/// The whole tree in a corner, with a frame round the part on screen.
class MiniMap extends StatelessWidget {
  const MiniMap({
    super.key,
    required this.scene,
    required this.view,
    required this.viewport,
  });

  final TreeScene scene;
  final TreeView view;
  final Size viewport;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;

    return ExcludeSemantics(
      child: Container(
        width: 92,
        height: 70,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: palette.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: CustomPaint(
          painter: MiniMapPainter(scene, view, viewport, palette),
        ),
      ),
    );
  }
}
