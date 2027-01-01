import '../models/import_notice.dart';
import '../models/mermaid_draft.dart';
import '../models/mermaid_words.dart';
import 'flow_reader.dart';
import 'mermaid_chart.dart';
import 'mermaid_text.dart';
import 'mind_map_reader.dart';
import 'tree_builder.dart';

final _byteOrderMark = RegExp('^\uFEFF');
final _lineBreak = RegExp(r'\r\n?');
final _fence = RegExp(
  r'^[ \t]*(`{3,}|~{3,})[ \t]*mermaid[^\n]*\n([\s\S]*?)^[ \t]*\1',
  multiLine: true,
);
final _frontMatter = RegExp(
  r'^---[ \t]*\n([\s\S]*?)\n---[ \t]*$',
  multiLine: true,
);
final _frontTitle = RegExp(r'^\s*title:\s*(.+)$', multiLine: true);
final _outerQuotes = RegExp('^["\']|["\']\$');
final _directive = RegExp(r'%%\{[\s\S]*?\}%%');
final _flowHeader = RegExp(
  r'(?:graph|flowchart)(?:-elk)?(?=[\s;]|$)\s*'
  r'(?:(?:TD|TB|BT|LR|RL|[<>^v])(?=[\s;]|$))?',
);
final _mindHeader = RegExp(r'mindmap\b');
final _otherHeader = RegExp(
  r'(sequenceDiagram|gantt|classDiagram|stateDiagram|erDiagram|journey|pie|'
  r'timeline|gitGraph|quadrantChart|xychart|sankey|block|kanban|C4\w+|'
  r'requirementDiagram|architecture|packet|radar|treemap|zenuml)(-\w+)*\b',
);
final _leadingSemicolon = RegExp(r'^\s*;');
final _looksLikeEdge = RegExp(r'--|==|-\.');
final _longSpace = RegExp(r'\s{2,}');
final _detailsLine = RegExp(r'^%%\s*@([^\s]+)\s+(.*)$');
final _detail = RegExp(r'(\w+)=(?:"([^"]*)"|(\S+))');

/// Reads flowcharts and mind maps, alone or inside Markdown, into trees.
MermaidDraft readMermaid(
  String source, {
  required MermaidWords words,
  required DateTime now,
}) {
  var name = '';
  var text = source
      .replaceFirst(_byteOrderMark, '')
      .replaceAll(_lineBreak, '\n');
  final fences = _fence.allMatches(text).toList();
  if (fences.isNotEmpty) {
    text = fences.map((fence) => fence[2]).join('\n');
  }
  text = text
      .replaceAllMapped(_frontMatter, (match) {
        final title = _frontTitle.firstMatch(match[1]!);
        if (title != null && name.isEmpty) {
          name = title[1]!.trim().replaceAll(_outerQuotes, '');
        }
        return '';
      })
      .replaceAll(_directive, '');

  final reading = _Reading(words)..read(text.split('\n'));
  final notices = <ImportNotice>[
    for (final kind in reading.skipped) ChartSkipped(kind),
    if (reading.unread > 0) LinesSkipped(reading.unread),
  ];

  final written = reading.charts.fold(0, (sum, c) => sum + c.nodes.length);
  // Far over the limit, so the trees are not worth working out.
  if (written > maxImportSteps * 2) {
    return MermaidDraft(size: written, notices: notices);
  }

  final trees = TreeBuilder(words: words, now: now);
  for (final (index, chart) in reading.charts.indexed) {
    trees.add(chart, index);
  }
  final size = trees.nodes.length;
  final fits = size <= maxImportSteps;
  return MermaidDraft(
    size: size,
    nodes: fits ? trees.nodes : const [],
    rootIds: fits ? trees.rootIds : const [],
    name: name,
    chartCount: reading.charts.length,
    markedCount: trees.markedCount,
    notices: [...trees.notices, ...notices],
  );
}

/// Goes through the lines, handing each to the chart it belongs to.
class _Reading {
  _Reading(this.words);

  final MermaidWords words;
  final charts = <MermaidChart>[];
  final skipped = <String>[];
  var unread = 0;

  MermaidChart? _chart;
  MindMapReader? _mindMap;

  /// Inside a chart of a kind that cannot be read.
  var _isOff = false;

  void read(List<String> lines) {
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i];
      var bare = line.trim();
      if (bare.isEmpty) continue;
      if (bare.startsWith('%%')) {
        _readDetails(bare);
        continue;
      }
      if (_flowHeader.matchAsPrefix(bare) case final header?) {
        _open(isMindMap: false);
        bare = bare
            .substring(header.end)
            .replaceFirst(_leadingSemicolon, '')
            .trim();
        line = bare;
        if (bare.isEmpty) continue;
      } else if (_mindHeader.matchAsPrefix(bare) != null) {
        _open(isMindMap: true);
        continue;
      } else if (_otherHeader.matchAsPrefix(bare) case final other?) {
        skipped.add(other[1]!);
        _chart = null;
        _isOff = true;
        continue;
      }
      if (_isOff) continue;
      // Lines without a header still count as a flowchart.
      if (_chart == null) {
        if (!_looksLikeEdge.hasMatch(bare)) continue;
        _open(isMindMap: false);
      }
      if (_mindMap case final mindMap?) {
        mindMap.read(line);
        continue;
      }
      // A label in quotes may run over several lines.
      var quotes = _quotesIn(line);
      if (quotes.isOdd) {
        final whole = StringBuffer(line);
        while (quotes.isOdd && i + 1 < lines.length) {
          final next = lines[++i];
          whole
            ..write(' ')
            ..write(next);
          quotes += _quotesIn(next);
        }
        line = whole.toString();
      }
      // Runs of spaces mean nothing and are slow to match across.
      for (final statement in splitStatements(
        line.replaceAll(_longSpace, ' '),
      )) {
        final understood = readFlowStatement(
          statement,
          _chart!,
          groupTitle: words.group,
        );
        if (!understood) unread++;
      }
    }
  }

  static int _quotesIn(String line) => '"'.allMatches(line).length;

  void _open({required bool isMindMap}) {
    final chart = MermaidChart(isMindMap: isMindMap);
    charts.add(chart);
    _chart = chart;
    _mindMap = isMindMap ? MindMapReader(chart) : null;
    _isOff = false;
  }

  /// `%% @id key=value key="value"`, as the export writes it.
  void _readDetails(String line) {
    final match = _detailsLine.firstMatch(line);
    if (match == null) return;
    _chart?.details[match[1]!] = {
      for (final detail in _detail.allMatches(match[2]!))
        detail[1]!: plainText(detail[2] ?? detail[3]!),
    };
  }
}
