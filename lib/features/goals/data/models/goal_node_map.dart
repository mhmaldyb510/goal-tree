import 'package:cloud_firestore/cloud_firestore.dart';

import 'goal_node.dart';
import 'node_link.dart';
import 'node_reminder.dart';

/// How a node is written in Firestore. Reading tolerates missing or odd fields,
/// which another version of the app may leave behind.
abstract final class GoalNodeMap {
  static Map<String, Object?> write(GoalNode node) => {
    'parentId': node.parentId,
    'title': node.title,
    'progress': node.progress,
    'createdAt': Timestamp.fromDate(node.createdAt),
    'lastActivityAt': Timestamp.fromDate(node.lastActivityAt),
    'deadline': _writeDate(node.deadline),
    'priority': node.priority.name,
    'description': node.description,
    'notes': node.notes,
    'why': node.why,
    'links': [
      for (final link in node.links) {'label': link.label, 'url': link.url},
    ],
    'paused': node.paused,
    'reminder': _writeReminder(node.reminder),
  };

  static GoalNode read(String id, Map<String, Object?> data) {
    final created = _time(data['createdAt']) ?? DateTime.now();

    return GoalNode(
      id: id,
      parentId: _text(data['parentId']).isEmpty
          ? null
          : _text(data['parentId']),
      title: _text(data['title']),
      progress: _int(data['progress'], 0).clamp(0, 100),
      createdAt: created,
      lastActivityAt: _time(data['lastActivityAt']) ?? created,
      deadline: _readDate(data['deadline']),
      priority:
          NodePriority.values.asNameMap()[data['priority']] ??
          NodePriority.medium,
      description: _text(data['description']),
      notes: _text(data['notes']),
      why: _text(data['why']),
      links: [
        if (data['links'] case final List<Object?> links)
          for (final link in links.whereType<Map<Object?, Object?>>())
            NodeLink(label: _text(link['label']), url: _text(link['url'])),
      ],
      paused: data['paused'] == true,
      reminder: _readReminder(data['reminder']),
    );
  }

  static String _text(Object? value) => value is String ? value : '';

  static int _int(Object? value, int fallback) =>
      value is num ? value.toInt() : fallback;

  static DateTime? _time(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  /// A calendar date as `yyyy-MM-dd`, so no time zone can move it.
  static String? _writeDate(DateTime? date) =>
      date?.toIso8601String().substring(0, 10);

  static DateTime? _readDate(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    return parsed == null
        ? null
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  static Map<String, Object?>? _writeReminder(NodeReminder? reminder) =>
      reminder == null
      ? null
      : {
          'enabled': reminder.enabled,
          'frequency': reminder.frequency.name,
          'hour': reminder.hour,
          'minute': reminder.minute,
        };

  static NodeReminder? _readReminder(Object? value) {
    if (value is! Map<Object?, Object?>) return null;
    return NodeReminder(
      enabled: value['enabled'] != false,
      frequency:
          ReminderFrequency.values.asNameMap()[value['frequency']] ??
          ReminderFrequency.everyDay,
      hour: _int(value['hour'], 9).clamp(0, 23),
      minute: _int(value['minute'], 0).clamp(0, 59),
    );
  }
}
