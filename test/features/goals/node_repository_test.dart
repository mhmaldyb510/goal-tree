import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/node_sample_data.dart';
import 'package:goal_tree/features/goals/data/models/goal_forest.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/node_reminder.dart';
import 'package:goal_tree/features/goals/data/repositories/node_repository.dart';

final _now = DateTime(2027, 1, 20, 12);

(NodeRepository, NodeMockDataSource) _repository({
  List<GoalNode>? nodes,
  Duration delay = Duration.zero,
}) {
  final source = NodeMockDataSource(
    nodes: nodes ?? sampleNodes(_now),
    delay: delay,
  );
  return (NodeRepository(source, now: () => _now), source);
}

List<String> _ids(Iterable<GoalNode> nodes) => [for (final n in nodes) n.id];

void main() {
  test('reads the sample goals in the order they were made', () async {
    final (repository, _) = _repository();

    final forest = await repository.watchForest().first;

    expect(_ids(forest.goals), ['usa', 'run', 'book']);
    expect(_ids(forest.childrenOf('usa')), ['prog', 'eng', 'visa', 'save']);
  });

  test('sends the trees again after a change', () async {
    final (repository, _) = _repository();
    final forests = <GoalForest>[];
    final watching = repository.watchForest().listen(forests.add);
    await pumpEventQueue();

    await repository.create(title: 'Learn to swim');
    await pumpEventQueue();
    await watching.cancel();

    expect(forests, hasLength(2));
    expect(forests.last.goals.last.title, 'Learn to swim');
  });

  test('a new goal is trimmed, stamped and reminded daily', () async {
    final (repository, _) = _repository(nodes: []);

    final goal = await repository.create(title: '  Swim  ', why: ' Health ');

    expect(goal.title, 'Swim');
    expect(goal.why, 'Health');
    expect(goal.lastActivityAt, _now);
    expect(goal.reminder!.enabled, isTrue);
    expect(goal.reminder!.hour, 9);
    expect((await repository.getForest()).goals.single.id, goal.id);
  });

  test('a step has no reason and no reminder', () async {
    final (repository, _) = _repository();

    final step = await repository.create(
      title: 'Find a tutor',
      parentId: 'eng',
      why: 'ignored',
    );

    expect(step.why, isEmpty);
    expect(step.reminder, isNull);
    final forest = await repository.getForest();
    expect(forest.childrenOf('eng').last.id, step.id);
  });

  test('the first step under another takes over its progress', () async {
    final (repository, _) = _repository();

    await repository.create(title: 'Listen', parentId: 'speak');
    await repository.create(title: 'Talk', parentId: 'speak');

    final forest = await repository.getForest();
    expect(forest.childrenOf('speak').map((n) => n.progress), [30, 0]);
  });

  test('a blank title is refused', () async {
    final (repository, _) = _repository(nodes: []);

    await expectLater(repository.create(title: '   '), throwsArgumentError);
    expect((await repository.getForest()).goals, isEmpty);
  });

  test('an edit counts as activity, a reminder change does not', () async {
    final (repository, _) = _repository();
    final before = (await repository.getForest()).node('book');

    await repository.setReminder('book', const NodeReminder(hour: 7));
    var after = (await repository.getForest()).node('book');
    expect(after.reminder!.hour, 7);
    expect(after.lastActivityAt, before.lastActivityAt);

    await repository.edit('book', (n) => n.copyWith(title: 'Her story'));
    after = (await repository.getForest()).node('book');
    expect(after.title, 'Her story');
    expect(after.lastActivityAt, _now);
  });

  test('marking a branch done can be undone', () async {
    final (repository, _) = _repository();

    final before = await repository.setDone('visa', done: true);
    var forest = await repository.getForest();
    expect(forest.leavesOf('visa').map((n) => n.progress), [100, 100]);
    expect(forest.node('v1').lastActivityAt, _now);

    await repository.restore(before);
    forest = await repository.getForest();
    expect(forest.leavesOf('visa').map((n) => n.progress), [0, 0]);
    expect(forest.node('v1').lastActivityAt, isNot(_now));
  });

  test('deleting takes the whole branch, and can be undone', () async {
    final (repository, _) = _repository();

    final removed = await repository.delete('eng');
    var forest = await repository.getForest();
    expect(_ids(removed), ['eng', 'speak', 'course', 'c1', 'c2', 'ielts']);
    expect(forest.find('c2'), isNull);
    expect(_ids(forest.childrenOf('usa')), ['prog', 'visa', 'save']);

    await repository.restore(removed);
    forest = await repository.getForest();
    expect(_ids(forest.childrenOf('usa')), ['prog', 'eng', 'visa', 'save']);
    expect(_ids(forest.childrenOf('course')), ['c1', 'c2']);
  });

  test('can be empty', () async {
    final (repository, _) = _repository(nodes: []);

    expect((await repository.watchForest().first).goals, isEmpty);
  });

  test('can be slow, to show a loading state', () async {
    final (repository, _) = _repository(
      delay: const Duration(milliseconds: 100),
    );
    var arrived = false;
    final watching = repository.watchForest().listen((_) => arrived = true);

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(arrived, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(arrived, isTrue);
    await watching.cancel();
  });

  test('can fail, to show an error state', () async {
    final (repository, source) = _repository();
    source.error = StateError('offline');

    await expectLater(repository.watchForest(), emitsError(isStateError));
    await expectLater(repository.create(title: 'Swim'), throwsStateError);
  });

  group('adding trees from a file', () {
    final read = [
      GoalNode(
        id: 's0:a',
        title: 'Swim',
        why: 'Health',
        createdAt: _now,
        lastActivityAt: _now,
      ),
      GoalNode(
        id: 's0:b',
        parentId: 's0:a',
        title: 'Class',
        createdAt: _now,
        lastActivityAt: _now,
        progress: 100,
      ),
      GoalNode(
        id: 's0:c',
        parentId: 's0:a',
        title: 'Lengths',
        createdAt: _now,
        lastActivityAt: _now,
      ),
      GoalNode(
        id: 's1:d',
        title: 'Bake',
        createdAt: _now,
        lastActivityAt: _now,
      ),
    ];

    test('gives new ids, keeps the shape and leaves reminders off', () async {
      final (repository, _) = _repository(nodes: []);

      final added = await repository.addTrees(read);
      final forest = await repository.getForest();

      expect([for (final g in forest.goals) g.title], ['Swim', 'Bake']);
      final swim = forest.goals.first;
      expect(
        [for (final n in forest.childrenOf(swim.id)) n.title],
        ['Class', 'Lengths'],
      );
      expect(swim.why, 'Health');
      expect(forest.goals.map((g) => g.reminder!.enabled), [false, false]);
      expect(forest.childrenOf(swim.id).first.reminder, isNull);
      expect(_ids(added).toSet().intersection(_ids(read).toSet()), isEmpty);
    });

    test('can join them as steps of one new goal', () async {
      final (repository, _) = _repository(nodes: []);

      await repository.addTrees(read, joinAs: ' Next year ');
      final forest = await repository.getForest();

      final top = forest.goals.single;
      expect(top.title, 'Next year');
      expect(top.reminder!.enabled, isFalse);
      final under = forest.childrenOf(top.id);
      expect([for (final n in under) n.title], ['Swim', 'Bake']);
      expect(under.map((n) => n.reminder), [null, null]);
    });

    test('can be taken back, leaving the rest', () async {
      final (repository, _) = _repository();
      final before = _ids((await repository.getForest()).goals);

      final added = await repository.addTrees(read);
      await repository.discard(added);

      expect(_ids((await repository.getForest()).goals), before);
    });
  });
}
