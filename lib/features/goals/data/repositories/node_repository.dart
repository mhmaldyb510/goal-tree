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
  /// The first step under another takes over its progress, so breaking a step
  /// down does not lose what was done.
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
    final isGoal = parentId == null;
    var carried = 0;
    if (parentId != null) {
      final forest = await getForest();
      if (!forest.hasChildren(parentId)) {
        carried = forest.node(parentId).progress;
      }
    }
    final now = _now();
    final node = GoalNode(
      id: _source.newId(),
      progress: carried,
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

  /// Adds whole trees, such as those read from a file. [nodes] come under
  /// temporary ids, parents before their steps. With [joinAs], their goals
  /// become steps of one new goal of that name. Returns what was added.
  Future<List<GoalNode>> addTrees(
    List<GoalNode> nodes, {
    String? joinAs,
  }) async {
    final now = _now();
    // Reminders are off, so that a large file does not set off many at once.
    const quiet = NodeReminder(enabled: false);
    final top = joinAs == null
        ? null
        : GoalNode(
            id: _source.newId(),
            title: joinAs.trim(),
            createdAt: now,
            lastActivityAt: now,
            reminder: quiet,
          );
    final ids = {for (final node in nodes) node.id: _source.newId()};
    final added = [
      ?top,
      for (final (index, node) in nodes.indexed)
        node.movedTo(
          id: ids[node.id]!,
          parentId: node.parentId == null ? top?.id : ids[node.parentId],
          // One apart, which keeps steps in the order they came.
          at: now.add(Duration(microseconds: index + 1)),
          reminder: node.parentId == null && top == null ? quiet : null,
        ),
    ];
    await _source.save(added);
    return added;
  }

  /// Takes back what [addTrees] added.
  Future<void> discard(List<GoalNode> nodes) =>
      _source.delete([for (final node in nodes) node.id]);

  /// Changes a node, which counts as activity. The change is applied to what
  /// is stored now, so it cannot undo an edit made in the meantime.
  Future<void> edit(String id, GoalNode Function(GoalNode) change) async {
    final node = (await getForest()).node(id);
    await _source.save([change(node).copyWith(lastActivityAt: _now())]);
  }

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
