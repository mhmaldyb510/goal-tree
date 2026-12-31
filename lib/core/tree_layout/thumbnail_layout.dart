import 'dart:math';
import 'dart:ui';

import 'tree_layout.dart';

/// Where each node of a small tree drawing sits. Port of `thumb()` in the
/// design.
Map<String, Offset> thumbnailLayout({
  required String rootId,
  required List<String> Function(String id) childrenOf,
  required Size size,
  required double dotRadius,
  bool rightToLeft = false,
}) {
  final placed = layoutTree(
    rootId: rootId,
    childrenOf: childrenOf,
    sizeOf: (_, _) => const Size(1, 0.001),
    siblingGap: 0.5,
    levelGap: 1,
    rightToLeft: rightToLeft,
  );
  final lefts = placed.map((node) => node.rect.left);
  final low = lefts.reduce(min);
  final high = lefts.reduce(max) + 1;
  final depth = max(1, placed.map((node) => node.depth).reduce(max));
  final rootRadius = dotRadius * 1.7;
  final stepX = min(
    (size.width - 2 * dotRadius - 4) / max(1, high - low - 1),
    size.width / 3,
  );
  final stepY = (size.height - rootRadius - dotRadius - 4) / depth;
  final wide = (high - low - 1) * stepX;

  return {
    for (final node in placed)
      node.id: Offset(
        (size.width - wide) / 2 + (node.rect.left - low) * stepX,
        rootRadius + 2 + node.depth * stepY,
      ),
  };
}
