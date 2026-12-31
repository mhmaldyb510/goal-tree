import 'dart:math';
import 'dart:ui';

/// How the tree is looked at: a point of the tree at `p` is drawn at
/// `offset + p * zoom`. The maths is the design's.
class TreeView {
  const TreeView(this.zoom, this.offset);

  static const minZoom = 0.3;
  static const maxZoom = 1.6;

  /// Automatic views never shrink the text further than this.
  static const readableZoom = 0.72;

  final double zoom;
  final Offset offset;

  /// The zoom at which the whole of [bounds] is inside [clear].
  static double fitZoom(Rect bounds, Rect clear) =>
      min(1, min((clear.width) / bounds.width, clear.height / bounds.height));

  static TreeView whole(Rect bounds, Rect clear) =>
      _place(bounds, clear, fitZoom(bounds, clear), bounds.topLeft);

  /// Readable, and on [focus] when the tree is too big to show at once.
  static TreeView onto(Rect bounds, Rect clear, Offset focus) =>
      _place(bounds, clear, max(fitZoom(bounds, clear), readableZoom), focus);

  static TreeView _place(Rect bounds, Rect clear, double zoom, Offset focus) {
    double axis(double low, double high, double from, double to, double on) {
      if ((to - from) * zoom <= high - low) {
        return (low + high - (from + to) * zoom) / 2;
      }
      // Centre on the focus without scrolling past either end.
      return min(
        low - from * zoom,
        max(high - to * zoom, (low + high) / 2 - on * zoom),
      );
    }

    return TreeView(
      zoom,
      Offset(
        axis(clear.left, clear.right, bounds.left, bounds.right, focus.dx),
        axis(clear.top, clear.bottom, bounds.top, bounds.bottom, focus.dy),
      ),
    );
  }

  /// Zooms by [factor], keeping the screen point [about] still.
  TreeView zoomed(double factor, Offset about) {
    final next = (zoom * factor).clamp(minZoom, maxZoom);
    return TreeView(next, about - (about - offset) * (next / zoom));
  }
}
