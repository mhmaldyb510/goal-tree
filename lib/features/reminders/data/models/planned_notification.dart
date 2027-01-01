enum NotificationRepeat { once, daily, weekly }

enum NotificationKind { reminder, quiet }

/// A notification waiting to be shown.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.repeat,
  });

  final int id;
  final NotificationKind kind;
  final String title;
  final String body;

  /// The first time it is shown, in the phone's time.
  final DateTime at;
  final NotificationRepeat repeat;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.body == body &&
      other.at == at &&
      other.repeat == repeat;

  @override
  int get hashCode => Object.hash(id, kind, title, body, at, repeat);

  @override
  String toString() => '${kind.name} $at ${repeat.name} "$title" "$body"';
}
