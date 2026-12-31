import 'dart:math';
import 'dart:ui';

/// The same path drawn as dashes.
Path dashPath(Path source, {required double dash, required double gap}) {
  final dashed = Path();
  for (final metric in source.computeMetrics()) {
    for (var start = 0.0; start < metric.length; start += dash + gap) {
      dashed.addPath(
        metric.extractPath(start, min(start + dash, metric.length)),
        Offset.zero,
      );
    }
  }
  return dashed;
}
