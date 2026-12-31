import 'package:material_ui/material_ui.dart';

import '../../tree_view.dart';

/// The faint dots behind the tree, which move and scale with it.
class GridPainter extends CustomPainter {
  const GridPainter(this.view, this.color);

  final TreeView view;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = 26 * view.zoom;
    final paint = Paint()..color = color;
    for (var x = view.offset.dx % gap; x < size.width; x += gap) {
      for (var y = view.offset.dy % gap; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(GridPainter old) =>
      old.view.zoom != view.zoom ||
      old.view.offset != view.offset ||
      old.color != color;
}
