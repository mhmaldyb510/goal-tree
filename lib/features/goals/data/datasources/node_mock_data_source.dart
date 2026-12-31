import 'dart:async';

import '../models/goal_node.dart';
import 'node_data_source.dart';

/// Keeps nodes in memory. Give it no nodes for the empty state, a delay for the
/// loading state, or an error for the failure state.
class NodeMockDataSource implements NodeDataSource {
  NodeMockDataSource({
    Iterable<GoalNode> nodes = const [],
    this.delay = Duration.zero,
    this.error,
  }) : _nodes = {for (final node in nodes) node.id: node};

  final Duration delay;

  /// While set, every read and write fails with it.
  Object? error;

  final Map<String, GoalNode> _nodes;
  final _changes = StreamController<List<GoalNode>>.broadcast();
  var _lastId = 0;

  @override
  Stream<List<GoalNode>> watchNodes() => Stream.multi((listener) async {
    try {
      await _respond();
    } catch (failure, stack) {
      listener.addError(failure, stack);
      await listener.close();
      return;
    }
    if (!listener.hasListener) return;
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
    listener.add(_snapshot());
  });

  @override
  Future<List<GoalNode>> getNodes() async {
    await _respond();
    return _snapshot();
  }

  @override
  String newId() => 'mock-${++_lastId}';

  @override
  Future<void> save(Iterable<GoalNode> nodes) async {
    await _respond();
    for (final node in nodes) {
      _nodes[node.id] = node;
    }
    _changes.add(_snapshot());
  }

  @override
  Future<void> delete(Iterable<String> ids) async {
    await _respond();
    ids.forEach(_nodes.remove);
    _changes.add(_snapshot());
  }

  @override
  Future<void> deleteEverything() async {
    await _respond();
    _nodes.clear();
    _changes.add(_snapshot());
  }

  List<GoalNode> _snapshot() => List.unmodifiable(_nodes.values);

  Future<void> _respond() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error case final failure?) throw failure;
  }
}
