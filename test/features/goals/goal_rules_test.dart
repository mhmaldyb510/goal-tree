import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/goal_rules.dart';

final _now = DateTime(2027, 1, 20, 12);

GoalNode _node(
  String id, {
  String? parent,
  int progress = 0,
  int quiet = 0,
  bool paused = false,
}) => GoalNode(
  id: id,
  parentId: parent,
  title: id,
  progress: progress,
  paused: paused,
  createdAt: DateTime(2026, 1, 1),
  lastActivityAt: DateTime(2027, 1, 20 - quiet, 12),
);

GoalForest _forest(List<GoalNode> nodes) => GoalForest(nodes, now: _now);

void main() {
  group('the sample goals read as in the design', () {
    final design = jsonDecode(
      File('test/fixtures/design_tree.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final forest = _forest(sampleNodes(_now));

    test('every node has the same content', () {
      final expected = (design['nodes'] as List).cast<Map<String, dynamic>>();
      expect(
        forest.goals.expand((g) => forest.branchOf(g.id)),
        hasLength(expected.length),
      );

      for (final want in expected) {
        final node = forest.node(want['id'] as String);
        expect(
          {
            'id': node.id,
            'parent': node.parentId,
            'title': node.title,
            'deadline': node.deadline?.toIso8601String().substring(0, 10),
            'priority': node.priority.name,
            'description': node.description,
            'notes': node.notes,
            'why': node.why,
            'links': [
              for (final l in node.links) {'label': l.label, 'url': l.url},
            ],
          },
          {
            for (final key in [
              'id',
              'parent',
              'title',
              'deadline',
              'priority',
              'description',
              'notes',
              'why',
              'links',
            ])
              key: want[key],
          },
        );
      }
    });

    test('every node follows the same rules', () {
      for (final want in (design['nodes'] as List).cast<Map>()) {
        final id = want['id'] as String;
        final count = forest.stepCountOf(id);
        expect(
          {
            'quietDays': forest.quietDaysOf(id),
            'progress': forest.progressOf(id),
            'done': forest.isDone(id),
            'stalled': forest.isStalled(id),
            'inStalledBranch': forest.isInStalledBranch(id),
            'stepsDone': count.done,
            'stepsTotal': count.total,
          },
          {
            for (final key in [
              'quietDays',
              'progress',
              'done',
              'stalled',
              'inStalledBranch',
              'stepsDone',
              'stepsTotal',
            ])
              key: want[key],
          },
          reason: id,
        );
      }
    });

    test('offers the same next steps', () {
      expect([
        for (final next in forest.upNext)
          {'goal': next.goal.id, 'step': next.step.id},
      ], design['upNext']);
    });
  });

  test('quiet days count calendar days, not spans of 24 hours', () {
    final forest = GoalForest([
      _node('goal').copyWith(lastActivityAt: DateTime(2027, 1, 19, 23, 50)),
    ], now: DateTime(2027, 1, 20, 0, 10));

    expect(forest.quietDaysOf('goal'), 1);
  });

  test('a branch is flagged on its 14th quiet day', () {
    expect(_forest([_node('a', quiet: 13)]).isStalled('a'), isFalse);
    expect(_forest([_node('a', quiet: 14)]).isStalled('a'), isTrue);
  });

  test('a finished branch is never flagged', () {
    final forest = _forest([_node('a', progress: 100, quiet: 90)]);

    expect(forest.isStalled('a'), isFalse);
  });

  test('a single step deeper down is not flagged by itself', () {
    final forest = _forest([
      _node('goal', quiet: 30),
      _node('branch', parent: 'goal', quiet: 30),
      _node('leaf', parent: 'branch', quiet: 30),
    ]);

    expect(forest.isStalled('leaf'), isFalse);
    expect(forest.isInStalledBranch('leaf'), isTrue);
  });

  test('a goal card warns about the goal, else its first quiet step', () {
    final quietGoal = _forest([
      _node('goal', quiet: 20),
      _node('a', parent: 'goal', quiet: 20),
    ]);
    final quietStep = _forest([
      _node('goal'),
      _node('a', parent: 'goal', quiet: 2),
      _node('b', parent: 'goal', quiet: 20),
    ]);

    expect(quietGoal.stalledWarningOf('goal')?.id, 'goal');
    expect(quietStep.stalledWarningOf('goal')?.id, 'b');
  });

  test('a paused branch is skipped by Up next but still counts', () {
    final forest = _forest([
      _node('goal'),
      _node('rest', parent: 'goal', paused: true, quiet: 30),
      _node('a', parent: 'rest', progress: 50, quiet: 30),
      _node('b', parent: 'goal'),
    ]);

    expect(forest.nextStepOf('goal')?.id, 'b');
    expect(forest.isStalled('rest'), isFalse);
    expect(forest.progressOf('goal'), 25);
  });

  test('a goal without steps offers nothing next', () {
    expect(_forest([_node('goal')]).upNext, isEmpty);
  });
}
