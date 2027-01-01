import '../../../goals/data/models/node_link.dart';

/// One chart as written, before it is made into a tree.
class MermaidChart {
  MermaidChart({required this.isMindMap});

  /// More lines than this are only loops and repeats.
  static const maxEdges = 5000;

  final bool isMindMap;

  /// In the order they first appear.
  final nodes = <String, ChartNode>{};
  final edges = <({String from, String to, String label})>[];
  final classes = <String, List<String>>{};

  /// Details kept in `%% @id` comments.
  final details = <String, Map<String, String>>{};
  final links = <String, List<NodeLink>>{};

  /// The subgraphs open where reading has got to.
  final openGroups = <String>[];
  var groupCount = 0;

  /// Adds a node, or fills in what was not said about it before.
  String see(String id, {String? label, List<String> classNames = const []}) {
    final node = nodes[id] ??= ChartNode(group: openGroups.lastOrNull);
    if (label != null && label.trim().isNotEmpty) node.label = label;
    for (final name in classNames) {
      addClass(id, name);
    }
    return id;
  }

  void addClass(String id, String name) => (classes[id] ??= []).add(name);

  void connect(String from, String to, [String label = '']) {
    if (edges.length < maxEdges) {
      edges.add((from: from, to: to, label: label));
    }
  }
}

class ChartNode {
  ChartNode({this.label, this.group});

  String? label;

  /// The subgraph it was written in.
  String? group;

  /// A subgraph, which is a step with the nodes in it as its steps.
  var isGroup = false;
}
