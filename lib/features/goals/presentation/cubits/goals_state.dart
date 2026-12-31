import '../../data/models/goal_forest.dart';

sealed class GoalsState {
  const GoalsState();
}

final class GoalsLoading extends GoalsState {
  const GoalsLoading();
}

final class GoalsLoaded extends GoalsState {
  const GoalsLoaded(this.forest);

  final GoalForest forest;
}

final class GoalsFailed extends GoalsState {
  const GoalsFailed();
}
