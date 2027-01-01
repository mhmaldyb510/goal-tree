import 'dart:math';

import 'goal_forest.dart';
import 'goal_node.dart';

/// A branch with no activity for this many days is flagged.
const stallDays = 14;

/// How progress, quiet time and next steps are read from the trees.
extension GoalRules on GoalForest {
  /// The average of the lowest-level steps, from 0 to 100.
  int progressOf(String id) {
    final leaves = leavesOf(id);
    final total = leaves.fold(0, (sum, node) => sum + node.progress);
    return (total / leaves.length).round();
  }

  bool isDone(String id) => leavesOf(id).every((node) => node.progress == 100);

  /// Lowest-level steps finished, out of all of them.
  ({int done, int total}) stepCountOf(String id) {
    final leaves = leavesOf(id);
    final done = leaves.where((node) => node.progress == 100).length;
    return (done: done, total: leaves.length);
  }

  /// Calendar days since the latest activity anywhere in the branch.
  int quietDaysOf(String id) =>
      branchOf(id).map((node) => _daysSince(node.lastActivityAt)).reduce(min);

  /// True if the node or one of its parents is paused.
  bool isPaused(String id) => lineageOf(id).any((node) => node.paused);

  /// Only goals, their direct steps and steps with their own steps are flagged,
  /// and only while unfinished and not paused.
  bool canGoQuiet(String id) {
    final subject = node(id);
    final parent = subject.parentId;
    final isBranch = parent == null || hasChildren(id) || node(parent).isGoal;
    return isBranch && !isPaused(id) && !isDone(id);
  }

  bool isStalled(String id) => canGoQuiet(id) && quietDaysOf(id) >= stallDays;

  /// True for a stalled node and for the unfinished nodes under it.
  bool isInStalledBranch(String id) =>
      !isDone(id) && lineageOf(id).any((node) => isStalled(node.id));

  /// The step to offer for a goal: one already started, else the first open one.
  GoalNode? nextStepOf(String goalId) {
    final open = [
      for (final leaf in leavesOf(goalId))
        if (leaf.id != goalId && leaf.progress < 100 && !isPaused(leaf.id))
          leaf,
    ];
    return open.where((leaf) => leaf.progress > 0).firstOrNull ??
        open.firstOrNull;
  }

  /// One next step for each goal that has one.
  List<({GoalNode goal, GoalNode step})> get upNext => [
    for (final goal in goals)
      if (nextStepOf(goal.id) case final step?) (goal: goal, step: step),
  ];

  /// What a goal's card warns about: the goal, or its first stalled step.
  GoalNode? stalledWarningOf(String goalId) => isStalled(goalId)
      ? node(goalId)
      : childrenOf(goalId).where((child) => isStalled(child.id)).firstOrNull;

  int _daysSince(DateTime moment) {
    DateTime day(DateTime t) {
      final local = t.toLocal();
      return DateTime.utc(local.year, local.month, local.day);
    }

    return max(0, day(now).difference(day(moment)).inDays);
  }
}
