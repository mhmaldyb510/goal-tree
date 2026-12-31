import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../tree_scene.dart';
import '../../tree_view.dart';

class MiniMapPainter extends CustomPainter {
  const MiniMapPainter(this.scene, this.view, this.viewport, this.palette);

  final TreeScene scene;
  final TreeView view;
  final Size viewport;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = scene.bounds;
    final scale = min(80 / bounds.width, 58 / bounds.height);
    final shift = size.center(Offset.zero) - bounds.center * scale;
    Rect onMap(Rect r) =>
        Rect.fromPoints(r.topLeft * scale, r.bottomRight * scale).shift(shift);

    for (final node in scene.nodes) {
      canvas.drawRect(onMap(node.rect), Paint()..color = palette.border);
    }
    final seen = Rect.fromPoints(
      -view.offset / view.zoom,
      (Offset(viewport.width, viewport.height) - view.offset) / view.zoom,
    );
    canvas.drawRect(
      onMap(seen),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.link,
    );
  }

  @override
  bool shouldRepaint(MiniMapPainter old) =>
      old.scene != scene ||
      old.view.zoom != view.zoom ||
      old.view.offset != view.offset ||
      old.viewport != viewport ||
      old.palette != palette;
}
