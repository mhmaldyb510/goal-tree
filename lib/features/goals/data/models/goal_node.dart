import 'node_link.dart';
import 'node_reminder.dart';

enum NodePriority { low, medium, high }

/// The longest title, typed or read from a file.
const maxTitleLength = 140;

/// A goal or one of its steps. A goal is a node without a parent.
class GoalNode {
  const GoalNode({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastActivityAt,
    this.parentId,
    this.progress = 0,
    this.deadline,
    this.priority = NodePriority.medium,
    this.description = '',
    this.notes = '',
    this.why = '',
    this.links = const [],
    this.paused = false,
    this.reminder,
  });

  final String id;
  final String? parentId;
  final String title;

  /// 0 to 100. Only counts on a node without steps of its own.
  final int progress;

  /// Sets the order of siblings.
  final DateTime createdAt;
  final DateTime lastActivityAt;

  /// A calendar date with no time zone, held as midnight UTC.
  final DateTime? deadline;
  final NodePriority priority;
  final String description;
  final String notes;

  /// Why the goal matters. Empty on steps.
  final String why;
  final List<NodeLink> links;
  final bool paused;

  /// Goals only.
  final NodeReminder? reminder;

  bool get isGoal => parentId == null;

  /// The same goal or step in another place, as when a file is added.
  GoalNode movedTo({
    required String id,
    required String? parentId,
    required DateTime at,
    NodeReminder? reminder,
  }) => GoalNode(
    id: id,
    parentId: parentId,
    createdAt: at,
    lastActivityAt: at,
    title: title,
    progress: progress,
    deadline: deadline,
    priority: priority,
    description: description,
    notes: notes,
    why: why,
    links: links,
    paused: paused,
    reminder: reminder,
  );

  /// [deadline] and [reminder] take a function, so they can be set to null.
  GoalNode copyWith({
    String? title,
    int? progress,
    DateTime? lastActivityAt,
    DateTime? Function()? deadline,
    NodePriority? priority,
    String? description,
    String? notes,
    String? why,
    List<NodeLink>? links,
    bool? paused,
    NodeReminder? Function()? reminder,
  }) => GoalNode(
    id: id,
    parentId: parentId,
    createdAt: createdAt,
    title: title ?? this.title,
    progress: progress ?? this.progress,
    lastActivityAt: lastActivityAt ?? this.lastActivityAt,
    deadline: deadline == null ? this.deadline : deadline(),
    priority: priority ?? this.priority,
    description: description ?? this.description,
    notes: notes ?? this.notes,
    why: why ?? this.why,
    links: links ?? this.links,
    paused: paused ?? this.paused,
    reminder: reminder == null ? this.reminder : reminder(),
  );
}
