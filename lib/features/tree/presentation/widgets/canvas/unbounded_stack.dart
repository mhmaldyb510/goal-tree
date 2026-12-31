import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A stack whose children can be tapped wherever they are, even outside its own
/// bounds. A tree reaches well past the screen it is drawn on.
class UnboundedStack extends Stack {
  const UnboundedStack({super.key, super.children})
    : super(clipBehavior: Clip.none);

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderUnboundedStack(
    textDirection: textDirection ?? Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderStack renderObject) {
    renderObject
      ..clipBehavior = clipBehavior
      ..textDirection = textDirection ?? Directionality.of(context);
  }
}

class _RenderUnboundedStack extends RenderStack {
  _RenderUnboundedStack({super.textDirection}) : super(clipBehavior: Clip.none);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!hitTestChildren(result, position: position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
