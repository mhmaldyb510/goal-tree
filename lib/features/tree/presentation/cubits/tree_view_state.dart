import '../../../../core/tree_layout/tree_layout.dart';

/// Which branches are unfolded and which way trees grow. Kept while the app
/// runs, so a tree looks as it was left.
class TreeViewState {
  const TreeViewState({
    this.open = const {},
    this.direction = TreeDirection.down,
  });

  final Set<String> open;
  final TreeDirection direction;
}
