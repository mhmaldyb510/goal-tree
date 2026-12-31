import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/goals/data/models/goal_node.dart';
import 'package:goal_tree/features/goals/data/models/goal_node_map.dart';
import 'package:goal_tree/features/goals/data/models/node_link.dart';
import 'package:goal_tree/features/goals/data/models/node_reminder.dart';

void main() {
  test('everything about a node survives being stored', () {
    final node = GoalNode(
      id: 'a',
      parentId: 'root',
      title: 'Read',
      progress: 40,
      createdAt: DateTime(2027, 1, 2, 3, 4),
      lastActivityAt: DateTime(2027, 2, 3, 4, 5),
      deadline: DateTime.utc(2027, 3, 4),
      priority: NodePriority.high,
      description: 'd',
      notes: 'n',
      why: 'w',
      links: const [NodeLink(label: 'site', url: 'https://example.com')],
      paused: true,
      reminder: const NodeReminder(
        enabled: false,
        frequency: ReminderFrequency.weekdays,
        hour: 7,
        minute: 30,
      ),
    );

    final stored = GoalNodeMap.write(node);
    final read = GoalNodeMap.read('a', stored);

    expect(stored['deadline'], '2027-03-04');
    expect(GoalNodeMap.write(read), stored);
    expect(read.deadline, node.deadline);
    expect(read.lastActivityAt, node.lastActivityAt);
    expect(read.reminder?.minute, 30);
  });

  test('a damaged document still reads', () {
    final read = GoalNodeMap.read('a', const {
      'title': 'Read',
      'progress': 250,
      'priority': 'urgent',
      'deadline': 'soon',
      'links': 'none',
    });

    expect(read.progress, 100);
    expect(read.priority, NodePriority.medium);
    expect(read.deadline, isNull);
    expect(read.links, isEmpty);
    expect(read.parentId, isNull);
  });
}
