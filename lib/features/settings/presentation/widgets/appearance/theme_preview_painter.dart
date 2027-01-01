import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';

/// A tiny tree in the colors of a theme. Auto shows two themes, half each.
class ThemePreviewPainter extends CustomPainter {
  const ThemePreviewPainter({required this.palette, this.night});

  final AppPalette palette;

  /// The dark half of the Auto preview.
  final AppPalette? night;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on the design's 106 by 84 board.
    canvas.scale(size.width / 106, size.height / 84);
    final dark = night ?? palette;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 53, 84),
      Paint()..color = palette.bg,
    );
    canvas.drawRect(
      const Rect.fromLTWH(53, 0, 53, 84),
      Paint()..color = dark.bg,
    );

    final line = Paint()
      ..color = palette.rim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final x in const [24.0, 53.0, 82.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(53, 30)
          ..cubicTo(53, 42, x, 40, x, 52),
        line,
      );
    }

    _card(
      canvas,
      const Rect.fromLTWH(33, 14, 40, 16),
      palette.fill,
      palette.rim,
      5,
    );
    for (final (index, left) in const [12.0, 41.0, 70.0].indexed) {
      final look = index == 2 ? dark : palette;
      _card(
        canvas,
        Rect.fromLTWH(left, 52, 24, 15),
        look.surface,
        look.border,
        4,
      );
    }
  }

  void _card(Canvas canvas, Rect rect, Color fill, Color edge, double radius) {
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(shape, Paint()..color = fill);
    canvas.drawRRect(
      shape,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(ThemePreviewPainter oldDelegate) =>
      oldDelegate.palette.fill != palette.fill ||
      oldDelegate.palette.bg != palette.bg ||
      oldDelegate.night?.bg != night?.bg;
}
