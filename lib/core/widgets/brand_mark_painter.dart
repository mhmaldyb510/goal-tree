import 'package:flutter/widgets.dart';

/// The logo's two strokes, drawn on a 64 by 64 grid as in the design.
class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(21);
    final path = Path()
      ..moveTo(46.32, 10.64)
      ..arcToPoint(
        const Offset(20.87, 43.81),
        radius: radius,
        largeArc: true,
        clockwise: false,
      )
      ..moveTo(32, 59)
      ..lineTo(32, 36)
      ..quadraticBezierTo(32, 26, 42, 26)
      ..lineTo(53, 26)
      ..arcToPoint(const Offset(43.13, 43.81), radius: radius);

    canvas
      ..scale(size.width / 64)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(BrandMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
