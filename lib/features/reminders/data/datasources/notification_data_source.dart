import '../models/planned_notification.dart';

/// The phone's notifications.
abstract interface class NotificationDataSource {
  Future<bool> isAllowed();

  /// Asks the person, where the phone has something to ask.
  Future<bool> requestPermission();

  /// Makes [plan] the only notifications waiting to be shown.
  Future<void> replaceWaiting(
    List<PlannedNotification> plan,
    Map<NotificationKind, String> kinds,
  );

  /// Removes everything, shown or waiting.
  Future<void> cancelAll();
}
