import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/tree/presentation/tree_view.dart';

const _clear = Rect.fromLTRB(10, 100, 390, 564);

void main() {
  test('a tree that fits is centred at full size', () {
    const bounds = Rect.fromLTRB(-100, 0, 100, 200);

    final view = TreeView.onto(bounds, _clear, Offset.zero);

    expect(view.zoom, 1);
    expect(view.offset.dx + bounds.center.dx, _clear.center.dx);
    expect(view.offset.dy + bounds.center.dy, _clear.center.dy);
  });

  test('a wide tree stays readable and centres on the focus', () {
    const bounds = Rect.fromLTRB(-1000, 0, 1000, 200);

    final view = TreeView.onto(bounds, _clear, const Offset(300, 100));

    expect(view.zoom, TreeView.readableZoom);
    expect(view.offset.dx + 300 * view.zoom, _clear.center.dx);
  });

  test('centring never scrolls past the end of the tree', () {
    const bounds = Rect.fromLTRB(-1000, 0, 1000, 200);

    final view = TreeView.onto(bounds, _clear, const Offset(-1000, 0));

    expect(view.offset.dx + bounds.left * view.zoom, _clear.left);
  });

  test('the whole view shows everything, however small', () {
    const bounds = Rect.fromLTRB(-1000, 0, 1000, 200);

    final view = TreeView.whole(bounds, _clear);

    expect(view.zoom, closeTo(0.19, 0.001));
    expect(view.offset.dx + bounds.left * view.zoom, closeTo(10, 0.001));
    expect(view.offset.dx + bounds.right * view.zoom, closeTo(390, 0.001));
  });

  test('zooming keeps the point under the finger and stops at the limits', () {
    const view = TreeView(1, Offset(20, 40));
    const about = Offset(200, 300);

    final closer = view.zoomed(1.25, about);
    expect(closer.zoom, 1.25);
    expect((about - closer.offset) / closer.zoom, about - view.offset);

    expect(view.zoomed(10, about).zoom, TreeView.maxZoom);
    expect(view.zoomed(0.01, about).zoom, TreeView.minZoom);
  });
}
