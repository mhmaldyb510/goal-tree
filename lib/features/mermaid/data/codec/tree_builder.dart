import '../../../goals/data/models/goal_node.dart';
import '../models/import_notice.dart';
import '../models/mermaid_words.dart';
import 'mermaid_chart.dart';
import 'mermaid_text.dart';

final _isoDate = RegExp(r'^\d{4}-\d\d-\d\d$');

/// Turns charts into strict trees, one parent each and no loops, and notes
/// whatever that changes.
class TreeBuilder {
  TreeBuilder({required this.words, required this.now});

  final MermaidWords words;
  final DateTime now;

  final nodes = <GoalNode>[];
  final rootIds = <String>[];
  final notices = <ImportNotice>[];
  var markedCount = 0;

  void add(MermaidChart chart, int index) {
    final read = {
      for (final MapEntry(key: id, value: node) in chart.nodes.entries)
        id: readTitle(node.label ?? id),
    };
    String title(String id) {
      final said = read[id]!.title;
      return said.isEmpty ? id : said;
    }

    final parentOf = <String, String>{};
    final childrenOf = {for (final id in chart.nodes.keys) id: <String>[]};
    final otherParents = <String, List<String>>{};
    final edgeLabels = <String, String>{};

    bool isAbove(String? from, String target) {
      for (var at = from; at != null; at = parentOf[at]) {
        if (at == target) return true;
      }
      return false;
    }

    void adopt(String parent, String child) {
      parentOf[child] = parent;
      childrenOf[parent]!.add(child);
    }

    for (final (:from, :to, :label) in chart.edges) {
      if (parentOf[to] == from) continue;
      if (isAbove(from, to)) {
        notices.add(
          from == to
              ? SelfLinkDropped(title(from))
              : LoopDropped(from: title(from), to: title(to)),
        );
        continue;
      }
      if (parentOf[to] case final kept?) {
        (otherParents[to] ??= []).add(title(from));
        notices.add(
          SecondParentNoted(
            title: title(to),
            keptUnder: title(kept),
            other: title(from),
          ),
        );
        continue;
      }
      adopt(from, to);
      if (label.trim().isNotEmpty) edgeLabels[to] = plainText(label).trim();
    }

    final dropped = <String>{};
    for (final MapEntry(key: id, value: node) in chart.nodes.entries) {
      final group = node.group;
      if (group != null && !parentOf.containsKey(id) && !isAbove(group, id)) {
        adopt(group, id);
      }
    }
    for (final MapEntry(key: id, value: node) in chart.nodes.entries) {
      if (node.isGroup &&
          childrenOf[id]!.isEmpty &&
          !parentOf.containsKey(id)) {
        dropped.add(id);
      }
    }

    // Parents before their steps, and steps in the order they came.
    final ordered = <String>[];
    void walk(String id) {
      ordered.add(id);
      childrenOf[id]!.forEach(walk);
    }

    for (final id in chart.nodes.keys) {
      if (parentOf.containsKey(id) || dropped.contains(id)) continue;
      rootIds.add('s$index:$id');
      walk(id);
    }

    /// What the text says about progress, if anything.
    final said = <String, int?>{};
    for (final id in ordered) {
      final written = double.tryParse(chart.details[id]?['progress'] ?? '');
      final classes = [
        for (final name in chart.classes[id] ?? const <String>[])
          ?classProgress(name),
      ];
      said[id] = written != null && written.isFinite
          ? written.clamp(0, 100).round()
          : classes.lastOrNull ?? read[id]!.progress;
      if (said[id] != null) markedCount++;
    }

    final progress = {for (final id in ordered) id: said[id] ?? 0};
    _finishSteps(ordered, childrenOf, said, progress, title);

    for (final id in ordered) {
      final details = chart.details[id] ?? const {};
      final parent = parentOf[id];
      final also = otherParents[id];
      nodes.add(
        GoalNode(
          id: 's$index:$id',
          parentId: parent == null ? null : 's$index:$parent',
          title: title(id),
          progress: progress[id]!,
          // One apart, so that the order is kept.
          createdAt: now.add(Duration(microseconds: nodes.length)),
          lastActivityAt: now,
          deadline: _date(details['due']),
          priority:
              NodePriority.values.asNameMap()[details['priority']
                  ?.toLowerCase()] ??
              NodePriority.medium,
          description: _firstSaid([details['desc'], edgeLabels[id]]),
          why: details['why'] ?? '',
          notes: [
            if (details['notes'] case final notes? when notes.isNotEmpty) notes,
            if (also != null) words.alsoPartOf(also),
          ].join('\n'),
          links: chart.links[id] ?? const [],
        ),
      );
    }
  }

  /// A finished parent finishes its steps, unless they say something
  /// themselves.
  void _finishSteps(
    List<String> ordered,
    Map<String, List<String>> childrenOf,
    Map<String, int?> said,
    Map<String, int> progress,
    String Function(String) title,
  ) {
    Iterable<String> under(String id) sync* {
      for (final child in childrenOf[id]!) {
        yield child;
        yield* under(child);
      }
    }

    for (final id in ordered) {
      if (childrenOf[id]!.isEmpty || said[id] != 100) continue;
      final below = under(id).toList();
      final leaves = [
        for (final step in below)
          if (childrenOf[step]!.isEmpty) step,
      ];
      if (below.every((step) => said[step] == null)) {
        for (final leaf in leaves) {
          progress[leaf] = 100;
        }
      } else if (leaves.any((leaf) => progress[leaf]! < 100)) {
        notices.add(FinishedGoalStillOpen(title(id)));
      }
    }
  }

  static String _firstSaid(List<String?> texts) =>
      texts.firstWhere((text) => text?.isNotEmpty ?? false, orElse: () => '')!;

  static DateTime? _date(String? text) {
    if (text == null || !_isoDate.hasMatch(text)) return null;
    final date = DateTime.parse('${text}T00:00:00Z');
    // A day that does not exist would otherwise roll into the next month.
    return date.toIso8601String().startsWith(text) ? date : null;
  }
}
