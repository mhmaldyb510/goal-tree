import 'flow_reader.dart';
import 'mermaid_chart.dart';

final _indent = RegExp(r'^\s*');
final _bracketed = RegExp(r'^[(\[{)]+"?(.*?)"?[)\]}(]+$');
final _startsWithMark = RegExp(r'^\[\s*[xX✓✔]?\s*\]');
final _spaces = RegExp(r'\s+');

/// Reads a mind map, where the indent says what is under what.
class MindMapReader {
  MindMapReader(this.chart);

  final MermaidChart chart;
  final _parents = <({int indent, String id})>[];
  String? _last;

  void read(String line) {
    final text = line.trim();
    final indent = _indent.firstMatch(line)![0]!.replaceAll('\t', '  ').length;
    if (text.startsWith(':::')) {
      if (_last case final last?) {
        for (final name in text.substring(3).trim().split(_spaces)) {
          chart.addClass(last, name);
        }
      }
      return;
    }
    // Icons.
    if (text.startsWith('::')) return;

    final token = readNodeToken(text);
    final isShaped =
        token?.label != null && text.substring(token!.end).trim().isEmpty;
    final bracketed = _bracketed.firstMatch(text);
    final id = 'm${chart.nodes.length}';
    chart.nodes[id] = ChartNode(
      label: isShaped
          ? token.label
          : bracketed != null && !_startsWithMark.hasMatch(text)
          ? bracketed[1]
          : text,
    );
    while (_parents.isNotEmpty && _parents.last.indent >= indent) {
      _parents.removeLast();
    }
    if (_parents.isNotEmpty) chart.connect(_parents.last.id, id);
    _parents.add((indent: indent, id: id));
    _last = id;
  }
}
