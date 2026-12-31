import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/tree_layout/tree_layout.dart';
import 'tree_view_state.dart';

class TreeViewCubit extends Cubit<TreeViewState> {
  TreeViewCubit() : super(const TreeViewState());

  void toggle(String id) => _set(
    state.open.contains(id)
        ? state.open.difference({id})
        : state.open.union({id}),
  );

  void unfold(Iterable<String> ids) => _set(state.open.union(ids.toSet()));

  void fold(Iterable<String> ids) => _set(state.open.difference(ids.toSet()));

  void toggleDirection() => emit(
    TreeViewState(
      open: state.open,
      direction: state.direction == TreeDirection.down
          ? TreeDirection.across
          : TreeDirection.down,
    ),
  );

  void _set(Set<String> open) =>
      emit(TreeViewState(open: open, direction: state.direction));
}
