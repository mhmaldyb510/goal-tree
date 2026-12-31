import 'package:material_ui/material_ui.dart';

import '../../tree_view.dart';
import '../../tree_view_tween.dart';

/// Glides between views, but follows a finger at once.
class ViewMotion extends StatelessWidget {
  const ViewMotion({
    super.key,
    required this.view,
    required this.isDragging,
    required this.builder,
    required this.child,
  });

  final TreeView view;
  final bool isDragging;
  final ValueWidgetBuilder<TreeView> builder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = isDragging || MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<TreeView>(
      tween: TreeViewTween(end: view),
      duration: still ? Duration.zero : const Duration(milliseconds: 280),
      curve: Curves.ease,
      builder: builder,
      child: child,
    );
  }
}
