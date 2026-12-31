import '../models/goal_node.dart';

/// Where goals and steps are kept.
abstract interface class NodeDataSource {
  /// Every node now, then again after each change.
  Stream<List<GoalNode>> watchNodes();

  Future<List<GoalNode>> getNodes();

  /// An id that no other node has.
  String newId();

  /// Adds or replaces. Completes once stored on this device, which need not
  /// mean it has reached a server.
  Future<void> save(Iterable<GoalNode> nodes);

  Future<void> delete(Iterable<String> ids);

  /// Removes all of this person's nodes from the server too, and fails if it
  /// cannot reach it.
  Future<void> deleteEverything();
}
