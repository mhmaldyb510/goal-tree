import 'package:flutter/widgets.dart';

/// Cuts the trailing bottom corner at an angle, the mark used by the tab bar and
/// progress bars.
class SlantClipper extends CustomClipper<Path> {
  const SlantClipper(this.textDirection, {required this.slant});

  final TextDirection textDirection;
  final double slant;

  @override
  Path getClip(Size size) {
    final cut = slant.clamp(0.0, size.width);
    final points = textDirection == TextDirection.ltr
        ? [
            Offset.zero,
            Offset(size.width, 0),
            Offset(size.width - cut, size.height),
            Offset(0, size.height),
          ]
        : [
            Offset.zero,
            Offset(size.width, 0),
            Offset(size.width, size.height),
            Offset(cut, size.height),
          ];
    return Path()..addPolygon(points, true);
  }

  @override
  bool shouldReclip(SlantClipper oldClipper) =>
      oldClipper.textDirection != textDirection || oldClipper.slant != slant;
}
