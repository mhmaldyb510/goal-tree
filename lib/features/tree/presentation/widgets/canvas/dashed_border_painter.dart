import 'package:material_ui/material_ui.dart';

import '../../../../../core/tree_layout/dash_path.dart';

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter(this.color, this.width, this.radius);

  final Color color;
  final double width;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(width / 2),
          Radius.circular(radius),
        ),
      );
    canvas.drawPath(
      dashPath(outline, dash: 5, gap: 4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color || old.width != width || old.radius != radius;
}
