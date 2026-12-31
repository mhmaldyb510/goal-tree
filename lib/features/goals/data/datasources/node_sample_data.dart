import '../models/goal_node.dart';
import '../models/node_link.dart';
import '../models/node_reminder.dart';

/// The design's three sample goals, with their activity dated back from [now].
List<GoalNode> sampleNodes(DateTime now) {
  var order = 0;
  DateTime daysAgo(int days) =>
      DateTime(now.year, now.month, now.day - days, now.hour, now.minute);

  GoalNode node(
    String id,
    String? parentId,
    String title, {
    int progress = 0,
    int quiet = 0,
    DateTime? due,
    NodePriority priority = NodePriority.medium,
    String description = '',
    String notes = '',
    String why = '',
    List<NodeLink> links = const [],
    NodeReminder? reminder,
  }) => GoalNode(
    id: id,
    parentId: parentId,
    title: title,
    progress: progress,
    createdAt: daysAgo(90).add(Duration(minutes: order++)),
    lastActivityAt: daysAgo(quiet),
    deadline: due,
    priority: priority,
    description: description,
    notes: notes,
    why: why,
    links: links,
    reminder: reminder,
  );

  const high = NodePriority.high;

  return [
    node(
      'usa',
      null,
      'Move to the USA',
      due: DateTime.utc(2028, 6, 30),
      priority: high,
      why:
          'To build things people use everywhere, and to live near my sister '
          'again.',
      reminder: const NodeReminder(hour: 8),
    ),
    node(
      'prog',
      'usa',
      'Improve programming skills',
      quiet: 3,
      due: DateTime.utc(2027, 9, 30),
    ),
    node(
      'p1',
      'prog',
      'Finish the data structures course',
      progress: 100,
      quiet: 12,
    ),
    node('port', 'prog', 'Build a portfolio site', quiet: 3),
    node(
      'p2',
      'port',
      'Choose three projects to show',
      progress: 100,
      quiet: 3,
    ),
    node(
      'p3',
      'port',
      'Write a short story for each',
      quiet: 3,
      due: DateTime.utc(2027, 2, 14),
    ),
    node('p4', 'prog', 'Solve 50 practice problems', progress: 40, quiet: 5),
    node(
      'eng',
      'usa',
      'Learn English',
      quiet: 1,
      due: DateTime.utc(2027, 6, 30),
      priority: high,
      description:
          'Reach a level where I can work, interview and make friends in '
          'English.',
      notes:
          'Speaking is my weak spot. Mornings work best, before the day gets '
          'busy.',
      links: const [
        NodeLink(label: 'IELTS test information', url: 'https://ielts.org'),
      ],
    ),
    node('speak', 'eng', 'Practice speaking every day', progress: 30, quiet: 1),
    node(
      'course',
      'eng',
      'Take English course',
      quiet: 1,
      due: DateTime.utc(2027, 4, 15),
      priority: high,
    ),
    node(
      'c1',
      'course',
      'Enroll in the evening class',
      progress: 100,
      quiet: 20,
    ),
    node(
      'c2',
      'course',
      'Finish the first six units',
      progress: 50,
      quiet: 1,
      due: DateTime.utc(2027, 2, 28),
    ),
    node(
      'ielts',
      'eng',
      'Book the IELTS exam',
      quiet: 6,
      due: DateTime.utc(2027, 5, 10),
    ),
    node(
      'visa',
      'usa',
      'Sort out the paperwork',
      quiet: 24,
      due: DateTime.utc(2027, 8, 31),
      priority: high,
      description: 'Know which visa fits and have every document ready.',
    ),
    node(
      'v1',
      'visa',
      'Compare visa types',
      quiet: 24,
      priority: high,
      links: const [
        NodeLink(label: 'US visa overview', url: 'https://travel.state.gov'),
      ],
    ),
    node(
      'v2',
      'visa',
      'Renew my passport',
      quiet: 24,
      due: DateTime.utc(2027, 3, 31),
    ),
    node(
      'save',
      'usa',
      'Save for the first six months',
      quiet: 8,
      due: DateTime.utc(2028, 3, 31),
    ),
    node(
      's1',
      'save',
      'Open a separate savings account',
      progress: 100,
      quiet: 30,
    ),
    node('s2', 'save', 'Set up a monthly transfer', progress: 100, quiet: 8),
    node(
      's3',
      'save',
      'Reach the halfway amount',
      progress: 20,
      quiet: 8,
      due: DateTime.utc(2027, 7, 31),
    ),
    node(
      'run',
      null,
      'Run a marathon',
      quiet: 2,
      due: DateTime.utc(2027, 10, 17),
      why: 'To prove to myself that I finish what I start.',
      reminder: const NodeReminder(
        frequency: ReminderFrequency.weekdays,
        hour: 18,
        minute: 30,
      ),
    ),
    node('base', 'run', 'Build a running base', quiet: 2),
    node('r1', 'base', 'Run 5 km without stopping', progress: 100, quiet: 9),
    node(
      'r2',
      'base',
      'Run three times a week for a month',
      progress: 60,
      quiet: 2,
    ),
    node('race', 'run', 'Train for race day', quiet: 2),
    node(
      'r3',
      'race',
      'Finish a half marathon',
      quiet: 5,
      due: DateTime.utc(2027, 5, 23),
    ),
    node('r4', 'race', 'Follow a 16-week plan', quiet: 2),
    node(
      'book',
      null,
      'Write my grandmother’s story',
      quiet: 31,
      due: DateTime.utc(2027, 12, 1),
      priority: NodePriority.low,
      why: 'Because nobody else remembers how she told it.',
      reminder: const NodeReminder(
        enabled: false,
        frequency: ReminderFrequency.everySunday,
        hour: 10,
      ),
    ),
    node('talk', 'book', 'Collect the family memories', quiet: 31),
    node('b1', 'talk', 'Record a call with my aunt', progress: 100, quiet: 40),
    node('b2', 'talk', 'Scan the photo albums', quiet: 31),
    node('draft', 'book', 'Draft the first chapter', quiet: 31),
  ];
}
