import '../models/planned_notification.dart';
import 'notification_data_source.dart';

/// Notifications that are only written down.
class NotificationMockDataSource implements NotificationDataSource {
  NotificationMockDataSource({this.allowed = true, this.grants = true});

  /// Whether the phone lets the app notify.
  bool allowed;

  /// What the person answers when asked.
  final bool grants;

  int requests = 0;
  int cancellations = 0;
  List<PlannedNotification> waiting = const [];

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    if (grants) allowed = true;
    return allowed;
  }

  @override
  Future<void> replaceWaiting(
    List<PlannedNotification> plan,
    Map<NotificationKind, String> kinds,
  ) async => waiting = List.unmodifiable(plan);

  @override
  Future<void> cancelAll() async {
    cancellations++;
    waiting = const [];
  }
}
