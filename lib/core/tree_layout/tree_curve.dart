import 'dart:ui';

import 'tree_layout.dart';

/// The curve joining a card to one of its steps. Port of `curve()` in the
/// design.
class TreeCurve {
  const TreeCurve(this.start, this.control1, this.control2, this.end);

  factory TreeCurve.between(Rect from, Rect to, TreeDirection direction) {
    if (direction == TreeDirection.across) {
      final leftward = to.left < from.left;
      final start = Offset(leftward ? from.left : from.right, from.center.dy);
      final end = Offset(leftward ? to.right : to.left, to.center.dy);
      final middle = (start.dx + end.dx) / 2;
      return TreeCurve(
        start,
        Offset(middle, start.dy),
        Offset(middle, end.dy),
        end,
      );
    }
    final start = from.bottomCenter;
    final end = to.topCenter;
    final middle = (start.dy + end.dy) / 2;
    return TreeCurve(
      start,
      Offset(start.dx, middle),
      Offset(end.dx, middle),
      end,
    );
  }

  final Offset start;
  final Offset control1;
  final Offset control2;
  final Offset end;

  Path toPath() => Path()
    ..moveTo(start.dx, start.dy)
    ..cubicTo(
      control1.dx,
      control1.dy,
      control2.dx,
      control2.dy,
      end.dx,
      end.dy,
    );
}
