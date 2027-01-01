import '../../../goals/data/models/goal_forest.dart';
import '../../../goals/data/models/goal_node.dart';
import '../../../goals/data/models/goal_rules.dart';

/// The colours of done, started and quiet steps, as 24-bit sRGB.
class MermaidColors {
  const MermaidColors({
    required this.fill,
    required this.rim,
    required this.onFill,
    required this.link,
    required this.ink,
    required this.warn,
    required this.warnEdge,
    required this.navy,
  });

  final int fill, rim, onFill, link, ink, warn, warnEdge, navy;
}

final _special = RegExp(r'[#"<>{}]|&(?=#?\w+;)|\r\n?|[\n\u2028\u2029]');
final _lineBreak = RegExp(r'^[\r\n\u2028\u2029]');
final _leadingMark = RegExp(r'^[\[✓✔✅☑☐⬜]');

/// Goals as a flowchart. With [withDetails], progress, dates, notes and links
/// are kept so that reading the text gives the same trees again.
String writeMermaid(
  GoalForest forest,
  Iterable<String> goalIds, {
  required bool withDetails,
  required bool across,
  required MermaidColors colors,
}) {
  final nodes = [for (final id in goalIds) ...forest.branchOf(id)];
  final names = {
    for (final (index, node) in nodes.indexed) node.id: 'n${index + 1}',
  };
  final lines = ['graph ${across ? 'LR' : 'TD'}'];
  final used = <String>{};

  for (final node in nodes) {
    final title = '"${_escapeTitle(node.title)}"';
    final hasSteps = forest.hasChildren(node.id);
    final shape = node.isGoal
        ? '([$title])'
        : hasSteps
        ? '[$title]'
        : '($title)';
    final style = !withDetails
        ? null
        : forest.isDone(node.id)
        ? 'done'
        : forest.isInStalledBranch(node.id)
        ? 'stalled'
        : !hasSteps && node.progress > 0
        ? 'active'
        : null;
    if (style != null) used.add(style);
    lines.add('  ${names[node.id]}$shape${style == null ? '' : ':::$style'}');
  }
  for (final node in nodes) {
    if (names[node.parentId] case final parent?) {
      lines.add('  $parent --> ${names[node.id]}');
    }
  }
  if (!withDetails) return '${lines.join('\n')}\n';

  for (final node in nodes) {
    for (final link in node.links) {
      final url = link.url.replaceAll('"', '%22');
      lines.add('  click ${names[node.id]} "$url" "${_escape(link.label)}"');
    }
  }
  for (final style in used) {
    lines.add('  classDef $style ${_look(style, colors)}');
  }
  for (final node in nodes) {
    final details = _details(node, hasSteps: forest.hasChildren(node.id));
    if (details.isNotEmpty) {
      lines.add('  %% @${names[node.id]} ${details.join(' ')}');
    }
  }
  return '${lines.join('\n')}\n';
}

List<String> _details(GoalNode node, {required bool hasSteps}) => [
  if (!hasSteps) 'progress=${node.progress}',
  if (node.deadline case final due?)
    'due=${due.toIso8601String().substring(0, 10)}',
  if (node.priority != NodePriority.medium) 'priority=${node.priority.name}',
  if (node.why.isNotEmpty) 'why="${_escape(node.why)}"',
  if (node.description.isNotEmpty) 'desc="${_escape(node.description)}"',
  if (node.notes.isNotEmpty) 'notes="${_escape(node.notes)}"',
];

/// Writes what would end a string or start a tag as an entity.
String _escape(String text) => text.replaceAllMapped(_special, (match) {
  final c = match[0]!;
  if (_lineBreak.hasMatch(c)) return '#10;';
  return switch (c) {
    '"' => '#quot;',
    '<' => '#lt;',
    '>' => '#gt;',
    _ => '#${c.codeUnitAt(0)};',
  };
});

/// Also keeps a title from being read as a percentage, a done mark, Markdown,
/// an icon or a formula.
String _escapeTitle(String title) => _escape(title)
    .replaceAll('%', '#37;')
    .replaceAll('**', '#42;#42;')
    .replaceAll('`', '#96;')
    .replaceAll(':fa-', '#58;fa-')
    .replaceAll(r'$$', '#36;#36;')
    .replaceFirstMapped(_leadingMark, (mark) => '#${mark[0]!.codeUnitAt(0)};');

String _look(String style, MermaidColors colors) {
  String hex(int color) =>
      '#${color.toRadixString(16).padLeft(6, '0').toUpperCase()}';

  return switch (style) {
    'done' =>
      'fill:${hex(colors.fill)},stroke:${hex(colors.rim)},'
          'color:${hex(colors.onFill)}',
    'active' =>
      'fill:#FFFFFF,stroke:${hex(colors.link)},color:${hex(colors.ink)}',
    _ =>
      'fill:${hex(colors.warn)},stroke:${hex(colors.warnEdge)},'
          'color:${hex(colors.navy)},stroke-dasharray:5 5',
  };
}
