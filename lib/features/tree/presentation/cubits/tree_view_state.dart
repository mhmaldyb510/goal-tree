/// Which branches are unfolded. Kept while the app runs, so a tree looks as it
/// was left.
class TreeViewState {
  const TreeViewState({this.open = const {}});

  final Set<String> open;
}
