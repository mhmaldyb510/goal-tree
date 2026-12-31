import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../tree_camera.dart';
import '../../tree_scene.dart';
import '../../tree_view.dart';
import 'grid_painter.dart';
import 'mini_map.dart';
import 'view_motion.dart';

/// The draggable, zoomable surface the tree is drawn on.
class TreeCanvas extends StatelessWidget {
  const TreeCanvas({
    super.key,
    required this.camera,
    required this.scene,
    required this.focusId,
    required this.content,
  });

  final TreeCamera camera;
  final TreeScene scene;

  /// The node an automatic view is centred on.
  final String focusId;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    final top = MediaQuery.paddingOf(context).top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        // Between the buttons at the top and the toolbar at the bottom.
        camera.clear = Rect.fromLTRB(
          10,
          top + 64,
          viewport.width - 10,
          viewport.height - 90,
        );
        final focus = scene.find(focusId) ?? scene.nodes.first;
        final chosen = TreeView.onto(
          scene.bounds,
          camera.clear,
          focus.rect.center,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (d) => camera.startGesture(d.localFocalPoint),
          onScaleUpdate: (d) =>
              camera.updateGesture(d.localFocalPoint, d.scale),
          onScaleEnd: (_) => camera.endGesture(),
          child: ValueListenableBuilder<TreeView?>(
            valueListenable: camera.manual,
            builder: (context, manual, child) => ViewMotion(
              view: camera.current = manual ?? chosen,
              isDragging: camera.isDragging || camera.snap,
              child: child!,
              builder: (context, view, tree) => Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: GridPainter(view, palette.line)),
                  ClipRect(
                    child: Transform(
                      transform: Matrix4.identity()
                        ..translateByDouble(
                          view.offset.dx,
                          view.offset.dy,
                          0,
                          1,
                        )
                        ..scaleByDouble(view.zoom, view.zoom, 1, 1),
                      child: tree,
                    ),
                  ),
                  if (view.zoom >
                      TreeView.fitZoom(scene.bounds, camera.clear) + 0.02)
                    PositionedDirectional(
                      end: 12,
                      bottom: 72,
                      child: IgnorePointer(
                        child: MiniMap(
                          scene: scene,
                          view: view,
                          viewport: viewport,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: content,
            ),
          ),
        );
      },
    );
  }
}
