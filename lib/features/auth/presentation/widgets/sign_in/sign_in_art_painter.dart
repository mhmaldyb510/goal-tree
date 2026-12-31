import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';

/// A small tree growing from done steps to a goal, on the design's
/// 342 by 206 drawing.
class SignInArtPainter extends CustomPainter {
  const SignInArtPainter(this.palette);

  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 342)
      ..translate(0, -6);

    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    /// The design's curves: start, first pull, end x, second pull, end.
    Path branch(
      double x,
      double y,
      double firstPull,
      double toX,
      double secondPull,
      double toY,
    ) => Path()
      ..moveTo(x, y)
      ..cubicTo(x, firstPull, toX, secondPull, toX, toY);

    final plain = Path()
      ..addPath(branch(171, 44, 84, 281, 64, 104), Offset.zero)
      ..addPath(branch(171, 122, 162, 219, 146, 184), Offset.zero)
      ..addPath(branch(281, 122, 160, 315, 150, 184), Offset.zero)
      ..addPath(branch(61, 122, 160, 98, 150, 184), Offset.zero);
    canvas.drawPath(plain, line(palette.border, 2));

    final grown = Path()
      ..addPath(branch(171, 44, 84, 61, 64, 104), Offset.zero)
      ..moveTo(171, 44)
      ..lineTo(171, 104)
      ..addPath(branch(61, 122, 160, 26, 150, 184), Offset.zero)
      ..addPath(branch(171, 122, 162, 158, 146, 184), Offset.zero);
    canvas
      ..drawPath(grown, line(palette.rim, 6))
      ..drawPath(grown, line(palette.fill, 4));

    void box(
      Rect rect,
      double radius,
      Color fill,
      Color edge, [
      double width = 1.5,
    ]) {
      final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      canvas
        ..drawRRect(shape, Paint()..color = fill)
        ..drawRRect(shape, line(edge, width));
    }

    box(const Rect.fromLTWH(111, 10, 120, 44), 16, palette.fill, palette.rim);
    for (final x in [25.0, 135.0]) {
      box(Rect.fromLTWH(x, 98, 72, 36), 12, palette.fill, palette.rim);
    }
    box(
      const Rect.fromLTWH(245, 98, 72, 36),
      12,
      palette.surface,
      palette.border,
    );
    for (final x in [12.0, 144.0]) {
      box(Rect.fromLTWH(x, 182, 28, 28), 8, palette.fill, palette.rim);
      canvas.drawPath(
        Path()
          ..moveTo(x + 8, 196.5)
          ..relativeLineTo(4, 4)
          ..relativeLineTo(8, -9),
        line(palette.onFill, 3),
      );
    }
    for (final x in [84.0, 301.0]) {
      box(Rect.fromLTWH(x, 182, 28, 28), 8, palette.surface, palette.border, 2);
    }
    box(
      const Rect.fromLTWH(205, 182, 28, 28),
      8,
      palette.warn,
      palette.warnEdge,
    );
  }

  @override
  bool shouldRepaint(SignInArtPainter old) => old.palette != palette;
}
