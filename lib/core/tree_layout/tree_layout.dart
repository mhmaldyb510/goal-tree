import 'dart:math';
import 'dart:ui';

enum TreeDirection { down, across }

/// A node that has been given a place in the drawing.
class PlacedNode {
  const PlacedNode({
    required this.id,
    required this.depth,
    required this.rect,
    this.parent,
  });

  final String id;
  final int depth;
  final Rect rect;
  final PlacedNode? parent;
}

/// Lays a tree out so that siblings sit as close as their branches allow and
/// parents are centred on their children. Port of `layout()` in the design.
///
/// The first branch is on the left, or on the right when [rightToLeft]. A
/// folded node is one whose [childrenOf] is empty. Parents come before their
/// children in the result, and the first entry is the root.
List<PlacedNode> layoutTree({
  required String rootId,
  required List<String> Function(String id) childrenOf,
  required Size Function(String id, int depth) sizeOf,
  required double siblingGap,
  required double levelGap,
  TreeDirection direction = TreeDirection.down,
  bool rightToLeft = false,
}) {
  final across = direction == TreeDirection.across;
  // The longest card at each depth, measured the way the tree grows.
  final longest = <double>[];

  _Branch measure(String id, int depth) {
    final size = sizeOf(id, depth);
    final breadth = across ? size.height : size.width;
    final length = across ? size.width : size.height;
    if (depth == longest.length) longest.add(0);
    longest[depth] = max(longest[depth], length);

    final children = [
      for (final child in childrenOf(id)) measure(child, depth + 1),
    ];
    // The outer edges of everything below this node, one pair per depth.
    final below = <(double, double)>[];
    final offsets = <double>[];
    for (final (index, child) in children.indexed) {
      var shift = index == 0 ? 0.0 : double.negativeInfinity;
      if (index > 0) {
        for (var k = 0; k < min(below.length, child.outline.length); k++) {
          shift = max(shift, below[k].$2 - child.outline[k].$1 + siblingGap);
        }
      }
      offsets.add(shift);
      for (final (k, (low, high)) in child.outline.indexed) {
        if (k == below.length) {
          below.add((low + shift, high + shift));
        } else {
          below[k] = (
            min(below[k].$1, low + shift),
            max(below[k].$2, high + shift),
          );
        }
      }
    }
    final middle = offsets.isEmpty ? 0.0 : (offsets.first + offsets.last) / 2;
    return _Branch(
      id: id,
      depth: depth,
      size: size,
      children: children,
      offsets: [for (final offset in offsets) offset - middle],
      outline: [
        (-breadth / 2, breadth / 2),
        for (final (low, high) in below) (low - middle, high - middle),
      ],
    );
  }

  final tree = measure(rootId, 0);
  final starts = <double>[0];
  for (final length in longest) {
    starts.add(starts.last + length + levelGap);
  }

  final placed = <PlacedNode>[];
  void place(_Branch branch, double centre, PlacedNode? parent) {
    final Size(:width, :height) = branch.size;
    final left = across ? starts[branch.depth] : centre - width / 2;
    final top = across ? centre - height / 2 : starts[branch.depth];
    final node = PlacedNode(
      id: branch.id,
      depth: branch.depth,
      parent: parent,
      // Right-to-left languages read the tree from the right.
      rect: Rect.fromLTWH(
        rightToLeft ? -left - width : left,
        top,
        width,
        height,
      ),
    );
    placed.add(node);
    for (final (index, child) in branch.children.indexed) {
      place(child, centre + branch.offsets[index], node);
    }
  }

  place(tree, 0, null);
  return placed;
}

class _Branch {
  const _Branch({
    required this.id,
    required this.depth,
    required this.size,
    required this.children,
    required this.offsets,
    required this.outline,
  });

  final String id;
  final int depth;
  final Size size;
  final List<_Branch> children;

  /// Where each child's centre sits, relative to this node's centre.
  final List<double> offsets;

  /// The outer edges of this branch at each depth, starting with its own.
  final List<(double, double)> outline;
}
