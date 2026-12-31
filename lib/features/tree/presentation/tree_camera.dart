import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'tree_view.dart';

/// Where the person has moved the tree to. While [manual] is null the view is
/// chosen for them.
class TreeCamera {
  final manual = ValueNotifier<TreeView?>(null);

  /// The view last shown, and the part of the screen not under any control.
  var current = const TreeView(1, Offset.zero);
  var clear = Rect.zero;
  var isDragging = false;

  /// Set when the next view must be shown without gliding to it.
  var snap = false;

  var _startView = const TreeView(1, Offset.zero);
  var _startFocal = Offset.zero;

  void startGesture(Offset focal) {
    isDragging = true;
    snap = false;
    _startView = current;
    _startFocal = focal;
  }

  /// Follows one finger by moving, and two by moving and zooming.
  void updateGesture(Offset focal, double scale) {
    final zoomed = _startView.zoomed(scale, _startFocal);
    manual.value = TreeView(zoomed.zoom, zoomed.offset + focal - _startFocal);
  }

  void endGesture() => isDragging = false;

  /// Keeps the tree point that moved from [before] to [after] still on screen.
  /// An automatic view is left to choose for itself.
  void hold(Offset before, Offset after) {
    final view = manual.value;
    if (view == null) return;
    snap = true;
    manual.value = TreeView(
      view.zoom,
      view.offset + (before - after) * view.zoom,
    );
  }

  void zoomBy(double factor) {
    snap = false;
    manual.value = current.zoomed(factor, clear.center);
  }

  void showAll(Rect bounds) {
    snap = false;
    manual.value = TreeView.whole(bounds, clear);
  }

  void reset() {
    snap = false;
    manual.value = null;
  }

  void dispose() => manual.dispose();
}
