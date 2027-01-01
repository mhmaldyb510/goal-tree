import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as time_zone_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/planned_notification.dart';
import 'notification_data_source.dart';

class NotificationLocalDataSource implements NotificationDataSource {
  NotificationLocalDataSource([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _icon = 'ic_notification';

  final FlutterLocalNotificationsPlugin _plugin;
  late final Future<void> _ready = _initialize();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> _initialize() async {
    time_zone_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> isAllowed() async {
    await _ready;
    if (_ios case final ios?) {
      return (await ios.checkPermissions())?.isEnabled ?? false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _ready;
    if (_ios case final ios?) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceWaiting(
    List<PlannedNotification> plan,
    Map<NotificationKind, String> kinds,
  ) async {
    await _ready;
    final here = await _zone();

    final kept = {for (final item in plan) item.id};
    for (final waiting in await _plugin.pendingNotificationRequests()) {
      if (!kept.contains(waiting.id)) await _plugin.cancel(id: waiting.id);
    }

    // Without leave for exact alarms, the phone may show them a little late.
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    for (final item in plan) {
      await _plugin.zonedSchedule(
        id: item.id,
        title: item.title,
        body: item.body,
        // The same moment, told in the phone's zone.
        scheduledDate: tz.TZDateTime.from(item.at, here),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            item.kind.name,
            kinds[item.kind]!,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            styleInformation: BigTextStyleInformation(item.body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: switch (item.repeat) {
          NotificationRepeat.once => null,
          NotificationRepeat.daily => DateTimeComponents.time,
          NotificationRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        },
      );
    }
  }

  /// Read every time, as the person may have travelled. A zone the database
  /// does not know, such as a bare offset, still gets the right moment; only
  /// repeats drift when its clocks change.
  Future<tz.Location> _zone() async {
    final zone = await FlutterTimezone.getLocalTimezone();
    try {
      return tz.getLocation(zone.identifier);
    } on tz.LocationNotFoundException {
      return tz.UTC;
    }
  }

  @override
  Future<void> cancelAll() async {
    await _ready;
    await _plugin.cancelAll();
  }
}
