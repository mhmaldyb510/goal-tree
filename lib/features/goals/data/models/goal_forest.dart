import 'goal_node.dart';

/// All goals and steps arranged as trees. The rules about progress and quiet
/// branches are in `goal_rules.dart`.
class GoalForest {
  GoalForest(Iterable<GoalNode> nodes, {required this.now}) {
    final ordered = nodes.toList()
      ..sort((a, b) {
        final byAge = a.createdAt.compareTo(b.createdAt);
        return byAge != 0 ? byAge : a.id.compareTo(b.id);
      });
    for (final node in ordered) {
      _nodes[node.id] = node;
      _children.putIfAbsent(node.parentId, () => []).add(node);
    }
  }

  /// The moment the rules are read at.
  final DateTime now;
  final _nodes = <String, GoalNode>{};
  final _children = <String?, List<GoalNode>>{};

  List<GoalNode> get goals => childrenOf(null);

  GoalNode? find(String id) => _nodes[id];

  /// The node with this id, which must exist.
  GoalNode node(String id) => _nodes[id]!;

  List<GoalNode> childrenOf(String? id) => _children[id] ?? const [];

  bool hasChildren(String id) => _children.containsKey(id);

  /// The node and everything under it, parents first.
  List<GoalNode> branchOf(String id) => [
    node(id),
    for (final child in childrenOf(id)) ...branchOf(child.id),
  ];

  /// The lowest-level steps under a node, or the node itself if it has none.
  List<GoalNode> leavesOf(String id) => hasChildren(id)
      ? [for (final child in childrenOf(id)) ...leavesOf(child.id)]
      : [node(id)];

  GoalNode goalOf(String id) => lineageOf(id).last;

  /// The node and its parents, ending at the goal.
  Iterable<GoalNode> lineageOf(String id) sync* {
    for (GoalNode? n = find(id); n != null;) {
      yield n;
      final parent = n.parentId;
      n = parent == null ? null : find(parent);
    }
  }
}
