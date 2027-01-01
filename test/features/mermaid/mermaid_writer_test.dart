import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/node_link.dart';
import 'package:goal_tree/features/mermaid/data/codec/mermaid_parser.dart';
import 'package:goal_tree/features/mermaid/data/codec/mermaid_writer.dart';
import 'package:goal_tree/features/mermaid/data/models/mermaid_words.dart';

const colors = MermaidColors(
  fill: 0xFDCF00,
  rim: 0x857C5C,
  onFill: 0x070A12,
  link: 0x8A5A00,
  ink: 0x070A12,
  warn: 0xFCA400,
  warnEdge: 0x8A5A00,
  navy: 0x070A12,
);

final now = DateTime.utc(2027, 1, 1, 12);
var _made = 0;

GoalNode node(
  String id,
  String title, {
  String? under,
  int progress = 0,
  DateTime? activeAt,
  DateTime? deadline,
  NodePriority priority = NodePriority.medium,
  String why = '',
  String description = '',
  String notes = '',
  List<NodeLink> links = const [],
}) => GoalNode(
  id: id,
  parentId: under,
  title: title,
  progress: progress,
  createdAt: now.add(Duration(seconds: _made++)),
  lastActivityAt: activeAt ?? now,
  deadline: deadline,
  priority: priority,
  why: why,
  description: description,
  notes: notes,
  links: links,
);

/// Each node as the parts a file has to carry, in tree order.
List<Object> shape(Iterable<GoalNode> nodes) {
  final forest = GoalForest(nodes, now: now);
  return [
    for (final goal in forest.goals)
      for (final n in forest.branchOf(goal.id))
        [
          n.title,
          n.parentId == null ? '' : forest.node(n.parentId!).title,
          forest.hasChildren(n.id) ? 'parent' : n.progress,
          n.deadline ?? 'no date',
          n.priority,
          n.why,
          n.description,
          n.notes,
          [for (final link in n.links) '${link.label} ${link.url}'],
        ],
  ];
}

String write(
  List<GoalNode> nodes, {
  bool withDetails = true,
  bool across = false,
}) {
  final forest = GoalForest(nodes, now: now);
  return writeMermaid(
    forest,
    [for (final goal in forest.goals) goal.id],
    withDetails: withDetails,
    across: across,
    colors: colors,
  );
}

List<GoalNode> readBack(String text) => readMermaid(
  text,
  words: MermaidWords(group: 'Group', alsoPartOf: (goals) => '$goals'),
  now: now,
).nodes;

void main() {
  test('writes goals, steps, edges, looks and details', () {
    final text = write([
      node('g', 'Bakery', why: 'Bread'),
      node('a', 'Learn', under: 'g'),
      node('b', 'Course', under: 'a', progress: 100),
      node(
        'c',
        'Market',
        under: 'a',
        progress: 50,
        priority: NodePriority.high,
        deadline: DateTime.utc(2027, 3, 9),
        links: const [NodeLink(label: 'site', url: 'https://example.com')],
      ),
    ], across: true);

    expect(text, '''
graph LR
  n1(["Bakery"])
  n2["Learn"]
  n3("Course"):::done
  n4("Market"):::active
  n1 --> n2
  n2 --> n3
  n2 --> n4
  click n4 "https://example.com" "site"
  classDef done fill:#FDCF00,stroke:#857C5C,color:#070A12
  classDef active fill:#FFFFFF,stroke:#8A5A00,color:#070A12
  %% @n1 why="Bread"
  %% @n3 progress=100
  %% @n4 progress=50 due=2027-03-09 priority=high
''');
  });

  test('marks a quiet branch', () {
    final long = now.subtract(const Duration(days: 20));
    final text = write([
      node('g', 'Goal', activeAt: long),
      node('a', 'Quiet', under: 'g', activeAt: long),
    ]);

    expect(text, contains('n2("Quiet"):::stalled'));
    expect(text, contains('classDef stalled'));
  });

  test('without details writes only the boxes and lines', () {
    final text = write([
      node('g', 'Goal', why: 'Because'),
      node('a', 'Step', under: 'g', progress: 100, notes: 'Note'),
    ], withDetails: false);

    expect(text, 'graph TD\n  n1(["Goal"])\n  n2("Step")\n  n1 --> n2\n');
  });

  test('export then import gives the same trees', () {
    const awkward = [
      'Say "hello" <b>not bold</b>',
      '[x] not done yet',
      '✓ not a tick',
      'Reach 50%',
      'Half: 50%',
      'Half (50%)',
      '**stars** and `ticks`',
      'Ends with a tick`',
      'Braces {{ }} and ]) brackets; done',
      'A #35; B &amp; C & D',
      'انتقل إلى أمريكا',
      'Emoji 🎯 goal',
      'graph TD --> not a header',
      '%%{init}%% --- end',
      'fa:fa-car drive',
      r'Save $$ now and $$$ later',
    ];
    final nodes = [
      node(
        'g',
        'Big "goal"',
        why: 'Two\nlines with "quotes" and #hash',
        description: 'AT&T; <br> stays',
        priority: NodePriority.low,
        deadline: DateTime.utc(2028, 12, 31),
      ),
      for (final (i, title) in awkward.indexed)
        node('s$i', title, under: 'g', progress: i * 7 % 101),
      node('deep', 'Parent step', under: 'g', notes: '100% sure\n```mermaid'),
      node(
        'leaf',
        'Leaf',
        under: 'deep',
        progress: 100,
        links: const [
          NodeLink(label: 'A "b"; c', url: 'https://example.com/a?b=1#c;d'),
          NodeLink(label: 'two', url: 'http://example.org'),
        ],
      ),
      node('second', 'Second goal'),
      node('only', 'Only step', under: 'second', progress: 35),
    ];

    final text = write(nodes);

    // Mermaid would draw the first as an icon and the second as a formula.
    expect(text, isNot(contains(':fa-')));
    expect(text, isNot(contains(r'$$')));
    expect(shape(readBack(text)), shape(nodes));
    // And once more, so nothing is escaped twice.
    expect(write(readBack(text)), text);
  });
}
