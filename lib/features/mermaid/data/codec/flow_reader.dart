import 'dart:math';

import '../../../goals/data/models/node_link.dart';
import 'mermaid_chart.dart';
import 'mermaid_text.dart';

// Matched where reading has got to, so a long line is read only once.
final _id = RegExp(
  r'\s*([\p{L}\p{N}_]+(?:[-.:/][\p{L}\p{N}_]+)*)',
  unicode: true,
);
final _attributes = RegExp(r'@\{([^}]*)\}');
final _attributeLabel = RegExp('label:\\s*(?:"([^"]*)"|\'([^\']*)\'|([^,]+))');
final _quoted = RegExp(r'\s*"([^"]*)"\s*');
final _classSuffix = RegExp(r':::([\w-]+)');
final _styling = RegExp(
  r'^(classDef|style|linkStyle|direction|accTitle|accDescr)\b',
);
final _classLine = RegExp(r'^class\s+(.+?)\s+([\w-]+)$');
final _clickLink = RegExp(
  r'^click\s+(\S+)\s+(?:href\s+)?"(https?://[^"]+)"(?:\s+"([^"]*)")?',
);
final _click = RegExp(r'^click\b');
final _subgraph = RegExp(r'^subgraph\b\s*(.*)$');
final _spaceBeforeBracket = RegExp(r'^(\S+)\s+(?=\[)');
final _outerQuotes = RegExp(r'^"|"$');
final _webScheme = RegExp(r'^https?://(www\.)?', caseSensitive: false);
final _and = RegExp(r'\s*&');
final _lineEnd = RegExp(r'\s*$');
final _edgeId = RegExp(r'\s*[\w-]+@(?=[-=<])');
final _labelledEdge = RegExp(
  r'\s*[<xo]?(?:--|==|-\.)\s*(?![-=.>])(?:"([^"]*)"|([^-=|"][^|"]*?))\s*'
  r'(?:-{2,}[>xo-]?|={2,}[>xo=]?|\.+-[>xo]?)',
);
final _edge = RegExp(
  r'\s*(?:<|[xo](?=[-=]{2}))?(?:-{2,}[>xo]?|={2,}[>xo]?|-\.+-[>xo]?|~{3,})',
);
final _pipeLabel = RegExp(r'\s*\|\s*"?([^|]*?)"?\s*\|');

/// Openers and closers of the node shapes, the longer ones first.
const _shapes = [
  ('(((', [')))']),
  ('((', ['))']),
  ('([', ['])']),
  ('[[', [']]']),
  ('[(', [')]']),
  ('{{', ['}}']),
  ('[/', ['/]', r'\]']),
  (r'[\', [r'\]', '/]']),
  ('(', [')']),
  ('[', [']']),
  ('{', ['}']),
  ('>', [']']),
];

typedef NodeToken = ({String id, String? label, int end, List<String> classes});

/// One node, `id`, `id[Label]` or `id@{ label: … }`, from [start] of [text].
NodeToken? readNodeToken(String text, [int start = 0]) {
  final idMatch = _id.matchAsPrefix(text, start);
  if (idMatch == null) return null;
  var at = idMatch.end;
  String? label;
  if (_attributes.matchAsPrefix(text, at) case final attributes?) {
    at = attributes.end;
    final named = _attributeLabel.firstMatch(attributes[1]!);
    label = named?[1] ?? named?[2] ?? named?[3];
  }
  for (final (opener, closers) in _shapes) {
    if (!text.startsWith(opener, at)) continue;
    final body = at + opener.length;
    final quoted = _quoted.matchAsPrefix(text, body);
    int? close;
    var closeLength = 0;
    for (final closer in closers) {
      final found = text.indexOf(closer, quoted?.end ?? body);
      if (found >= 0 && (close == null || found < close)) {
        close = found;
        closeLength = closer.length;
      }
    }
    if (close == null) continue;
    label = quoted?[1] ?? text.substring(body, close);
    at = close + closeLength;
    break;
  }
  final classes = <String>[];
  var suffix = _classSuffix.matchAsPrefix(text, at);
  while (suffix != null) {
    classes.add(suffix[1]!);
    at = suffix.end;
    suffix = _classSuffix.matchAsPrefix(text, at);
  }
  return (id: idMatch[1]!, label: label, end: at, classes: classes);
}

/// Splits a line at semicolons that are not inside quotes or brackets.
List<String> splitStatements(String line) {
  final parts = <String>[];
  var start = 0;
  var depth = 0;
  var isQuoted = false;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == '"') {
      isQuoted = !isQuoted;
    } else if (isQuoted) {
      continue;
    } else if ('[({'.contains(c)) {
      depth++;
    } else if ('])}'.contains(c)) {
      depth = max(0, depth - 1);
    } else if (c == ';' && depth == 0) {
      parts.add(line.substring(start, i));
      start = i + 1;
    }
  }
  parts.add(line.substring(start));
  return [
    for (final part in parts)
      if (part.trim().isNotEmpty) part.trim(),
  ];
}

/// Reads one flowchart statement into [chart]. False if it is not understood.
bool readFlowStatement(
  String statement,
  MermaidChart chart, {
  required String groupTitle,
}) {
  if (_styling.hasMatch(statement)) return true;
  if (_classLine.firstMatch(statement) case final match?) {
    for (final id in match[1]!.split(',')) {
      chart.addClass(id.trim(), match[2]!);
    }
    return true;
  }
  if (_clickLink.firstMatch(statement) case final match?) {
    final url = match[2]!;
    final label = match[3];
    (chart.links[match[1]!] ??= []).add(
      NodeLink(
        url: url,
        label: label == null || label.isEmpty
            ? url.replaceFirst(_webScheme, '')
            : plainText(label),
      ),
    );
    return true;
  }
  if (_click.hasMatch(statement)) return true;
  if (_subgraph.firstMatch(statement) case final match?) {
    _openGroup(match[1]!, chart, groupTitle);
    return true;
  }
  if (statement == 'end') {
    if (chart.openGroups.isNotEmpty) chart.openGroups.removeLast();
    return true;
  }
  return _readChain(statement, chart);
}

void _openGroup(String rest, MermaidChart chart, String fallbackTitle) {
  final token = readNodeToken(
    rest.replaceFirstMapped(_spaceBeforeBracket, (match) => match[1]!),
  );
  final whole = rest.trim().replaceAll(_outerQuotes, '');
  final named = token?.label != null;
  final id = named
      ? token!.id
      : whole.isEmpty
      ? 'group${chart.groupCount}'
      : whole;
  final node = chart.nodes[id] ??= ChartNode();
  node
    ..label = named ? token!.label : (whole.isEmpty ? fallbackTitle : whole)
    ..isGroup = true
    ..group = chart.openGroups.lastOrNull;
  chart
    ..groupCount += 1
    ..openGroups.add(id);
}

/// `a & b -->|why| c --> d`
bool _readChain(String statement, MermaidChart chart) {
  var at = 0;
  Set<String>? from;
  var label = '';
  while (true) {
    final to = <String>{};
    while (true) {
      final token = readNodeToken(statement, at);
      if (token == null) return false;
      to.add(
        chart.see(token.id, label: token.label, classNames: token.classes),
      );
      at = token.end;
      final and = _and.matchAsPrefix(statement, at);
      if (and == null) break;
      at = and.end;
    }
    for (final a in from ?? const <String>{}) {
      for (final b in to) {
        chart.connect(a, b, label);
      }
    }
    if (_lineEnd.matchAsPrefix(statement, at) != null) return true;
    at = _edgeId.matchAsPrefix(statement, at)?.end ?? at;
    label = '';
    var edge = _labelledEdge.matchAsPrefix(statement, at);
    if (edge != null) {
      label = edge[1] ?? edge[2]!;
    } else {
      edge = _edge.matchAsPrefix(statement, at);
      if (edge == null) return false;
    }
    // A hidden line, `~~~`, is only for placing things.
    final isHidden = edge[0]!.endsWith('~~~');
    at = edge.end;
    if (_pipeLabel.matchAsPrefix(statement, at) case final pipe?) {
      label = pipe[1]!;
      at = pipe.end;
    }
    from = isHidden ? null : to;
  }
}
