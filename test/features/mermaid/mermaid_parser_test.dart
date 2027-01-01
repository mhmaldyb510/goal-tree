import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/mermaid/data/codec/mermaid_parser.dart';
import 'package:goal_tree/features/mermaid/data/models/import_notice.dart';
import 'package:goal_tree/features/mermaid/data/models/mermaid_draft.dart';
import 'package:goal_tree/features/mermaid/data/models/mermaid_words.dart';

final words = MermaidWords(
  group: 'Group',
  alsoPartOf: (goals) =>
      'Also part of ${goals.map((goal) => '“$goal”').join(' and ')}.',
);

MermaidDraft read(String text) =>
    readMermaid(text, words: words, now: DateTime.utc(2027));

/// A draft as the fixture records the design's result.
Map<String, Object?> summary(MermaidDraft draft) {
  final titles = {for (final node in draft.nodes) node.id: node.title};
  return {
    'name': draft.name,
    'headers': draft.chartCount,
    'marks': draft.markedCount,
    'issues': draft.notices.length,
    'roots': [for (final id in draft.rootIds) titles[id]],
    'nodes': [
      for (final node in draft.nodes)
        {
          'title': node.title,
          'parent': titles[node.parentId],
          'progress': node.progress,
          'due': node.deadline?.toIso8601String().substring(0, 10) ?? '',
          'priority': node.priority.name,
          'description': node.description,
          'why': node.why,
          'notes': node.notes,
          'links': [
            for (final link in node.links) [link.label, link.url],
          ],
        },
    ],
  };
}

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/design_mermaid.json').readAsStringSync(),
  ) as Map<String, Object?>;

  group('reads as the design does', () {
    for (final MapEntry(key: name, value: value) in fixture.entries) {
      test(name, () {
        final expected = {...value! as Map<String, Object?>};
        final text = expected.remove('text')! as String;

        expect(summary(read(text)), expected);
      });
    }
  });

  test('says what it changed to fit a tree', () {
    final notices = read(
      'graph TD\n  a[A] --> b[B]\n  b --> a\n  c[C] --> b\n  a --> a',
    ).notices;

    expect(notices.whereType<LoopDropped>().single.from, 'B');
    expect(notices.whereType<SelfLinkDropped>().single.title, 'A');
    final second = notices.whereType<SecondParentNoted>().single;
    expect((second.title, second.keptUnder, second.other), ('B', 'A', 'C'));
  });

  test('keeps siblings in the order written', () {
    final draft = read('graph TD\n  r --> c\n  r --> a\n  r --> b');
    final times = [for (final node in draft.nodes) node.createdAt];

    expect([for (final n in draft.nodes) n.title], ['r', 'c', 'a', 'b']);
    expect(times, [...times]..sort());
    expect(times.toSet(), hasLength(4));
  });

  test('a date that does not exist is left out', () {
    final draft = read('graph TD\n  a --> b\n  %% @b due=2027-02-30');

    expect(draft.nodes.last.deadline, isNull);
  });

  test('a long title is cut without splitting a character', () {
    final title = '${'a' * 139}😀 and more';
    final got = read('graph TD\n  x["$title"] --> y').nodes.first.title;

    expect(got, 'a' * 139);
  });

  test('an entity for half a character is left as written', () {
    final got = read('graph TD\n  x["A #55296; B #0;"] --> y').nodes.first;

    expect(got.title, 'A #55296; B #0;');
  });

  group('limits', () {
    String chain(int count) =>
        'graph TD\n${[for (var i = 1; i < count; i++) '  n0 --> n$i'].join('\n')}';

    test('takes 400 steps', () {
      final draft = read(chain(400));

      expect(draft.size, 400);
      expect(draft.nodes, hasLength(400));
    });

    test('counts but does not keep more than that', () {
      final draft = read(chain(401));

      expect(draft.size, 401);
      expect(draft.nodes, isEmpty);
    });

    test('a very long line or run of spaces is read in good time', () {
      final clock = Stopwatch()..start();

      read('graph TD\n  a${' --> a' * 60000}');
      read('graph TD\n  a --${' ' * 200000}x');
      final deep = read(
        'graph TD\n  ${[for (var i = 0; i < 100000; i++) 'n$i'].join(' --> ')}',
      );

      expect(deep.size, 100000);
      expect(clock.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });
}
