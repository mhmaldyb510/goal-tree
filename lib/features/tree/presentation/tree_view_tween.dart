import 'package:flutter/widgets.dart';

import 'tree_view.dart';

class TreeViewTween extends Tween<TreeView> {
  TreeViewTween({super.end});

  @override
  TreeView lerp(double t) => TreeView(
    begin!.zoom + (end!.zoom - begin!.zoom) * t,
    Offset.lerp(begin!.offset, end!.offset, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is TreeViewTween &&
      other.end?.zoom == end?.zoom &&
      other.end?.offset == end?.offset;

  @override
  int get hashCode => Object.hash(end?.zoom, end?.offset);
}
