enum ReminderFrequency { everyDay, weekdays, everySunday }

/// When to be reminded of a goal.
class NodeReminder {
  const NodeReminder({
    this.enabled = true,
    this.frequency = ReminderFrequency.everyDay,
    this.hour = 9,
    this.minute = 0,
  });

  final bool enabled;
  final ReminderFrequency frequency;
  final int hour;
  final int minute;

  NodeReminder copyWith({
    bool? enabled,
    ReminderFrequency? frequency,
    int? hour,
    int? minute,
  }) => NodeReminder(
    enabled: enabled ?? this.enabled,
    frequency: frequency ?? this.frequency,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );
}
