import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/goal_forest.dart';
import '../../data/models/goal_node.dart';
import '../../data/models/node_reminder.dart';
import '../../data/repositories/node_repository.dart';
import 'goals_state.dart';

/// The goals as they are now, shared by every screen, and the changes to them.
class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit(this._repository) : super(const GoalsLoading()) {
    load();
  }

  final NodeRepository _repository;
  StreamSubscription<GoalForest>? _watching;

  /// Starts reading again, after a failure too.
  void load() {
    emit(const GoalsLoading());
    _watching?.cancel();
    _watching = _repository.watchForest().listen(
      (forest) => emit(GoalsLoaded(forest)),
      onError: (Object _) => emit(const GoalsFailed()),
    );
  }

  Future<GoalNode> create({
    required String title,
    String? parentId,
    String why = '',
    String description = '',
    DateTime? deadline,
    NodePriority priority = NodePriority.medium,
  }) => _repository.create(
    title: title,
    parentId: parentId,
    why: why,
    description: description,
    deadline: deadline,
    priority: priority,
  );

  Future<void> edit(String id, GoalNode Function(GoalNode) change) =>
      _repository.edit(id, change);

  Future<void> setReminder(String id, NodeReminder reminder) =>
      _repository.setReminder(id, reminder);

  /// Returns the steps as they were, for Undo.
  Future<List<GoalNode>> setDone(String id, {required bool done}) =>
      _repository.setDone(id, done: done);

  /// Returns what was removed, for Undo.
  Future<List<GoalNode>> delete(String id) => _repository.delete(id);

  Future<void> restore(List<GoalNode> nodes) => _repository.restore(nodes);

  /// Adds trees read from a file. Returns what was added, for Undo.
  Future<List<GoalNode>> addTrees(List<GoalNode> nodes, {String? joinAs}) =>
      _repository.addTrees(nodes, joinAs: joinAs);

  Future<void> discard(List<GoalNode> nodes) => _repository.discard(nodes);

  @override
  Future<void> close() {
    _watching?.cancel();
    return super.close();
  }
}
