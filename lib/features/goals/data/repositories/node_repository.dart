import '../datasources/node_data_source.dart';
import '../models/goal_forest.dart';
import '../models/goal_node.dart';
import '../models/node_reminder.dart';

/// Reads and changes goals. Every change that counts as progress is stamped, so
/// quiet branches can be told apart.
class NodeRepository {
  NodeRepository(this._source, {this._now = DateTime.now});

  final NodeDataSource _source;
  final DateTime Function() _now;

  Stream<GoalForest> watchForest() => _source.watchNodes().map(_forest);

  Future<GoalForest> getForest() async => _forest(await _source.getNodes());

  /// Adds a goal, or a step under [parentId]. A new goal gets a daily reminder.
  Future<GoalNode> create({
    required String title,
    String? parentId,
    String why = '',
    String description = '',
    DateTime? deadline,
    NodePriority priority = NodePriority.medium,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'is empty');
    }
    final now = _now();
    final isGoal = parentId == null;
    final node = GoalNode(
      id: _source.newId(),
      parentId: parentId,
      title: title.trim(),
      why: isGoal ? why.trim() : '',
      description: description.trim(),
      deadline: deadline,
      priority: priority,
      createdAt: now,
      lastActivityAt: now,
      reminder: isGoal ? const NodeReminder() : null,
    );
    await _source.save([node]);
    return node;
  }

  /// Saves an edit, which counts as activity.
  Future<void> update(GoalNode node) =>
      _source.save([node.copyWith(lastActivityAt: _now())]);

  /// Changing a reminder is not progress, so the branch stays as quiet as it
  /// was.
  Future<void> setReminder(String id, NodeReminder reminder) async {
    final node = (await getForest()).node(id);
    await _source.save([node.copyWith(reminder: () => reminder)]);
  }

  /// Marks every step under [id] done or not done. Returns them as they were,
  /// for Undo.
  Future<List<GoalNode>> setDone(String id, {required bool done}) async {
    final before = (await getForest()).leavesOf(id);
    final now = _now();
    await _source.save([
      for (final node in before)
        node.copyWith(progress: done ? 100 : 0, lastActivityAt: now),
    ]);
    return before;
  }

  /// Deletes a node and everything under it. Returns them, for Undo.
  Future<List<GoalNode>> delete(String id) async {
    final removed = (await getForest()).branchOf(id);
    await _source.delete([for (final node in removed) node.id]);
    return removed;
  }

  /// Puts nodes back exactly as they were.
  Future<void> restore(List<GoalNode> nodes) => _source.save(nodes);

  GoalForest _forest(List<GoalNode> nodes) => GoalForest(nodes, now: _now());
}
