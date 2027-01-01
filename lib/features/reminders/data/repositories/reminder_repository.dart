import 'package:flutter/foundation.dart';

import '../../../goals/data/models/goal_forest.dart';
import '../datasources/notification_data_source.dart';
import '../datasources/reminder_prefs_data_source.dart';
import '../models/planned_notification.dart';
import '../models/reminder_prefs.dart';
import '../models/reminder_texts.dart';
import 'reminder_planner.dart';

/// Keeps the phone's waiting notifications in step with the goals.
class ReminderRepository {
  ReminderRepository(
    this._notifications,
    this._prefs, {
    this._now = DateTime.now,
  });

  final NotificationDataSource _notifications;
  final ReminderPrefsDataSource _prefs;
  final DateTime Function() _now;

  /// Changes reach the phone one after another, so the latest one wins.
  Future<void>? _queue;
  List<PlannedNotification>? _planned;

  ReminderPrefs readPrefs() => _prefs.read();

  Future<void> savePrefs(ReminderPrefs prefs) => _prefs.save(prefs);

  Future<bool> isAllowed() => _notifications.isAllowed();

  Future<bool> requestPermission() async {
    await _prefs.markPermissionAsked();
    return _notifications.requestPermission();
  }

  Future<void> schedule(GoalForest forest, ReminderTexts texts) {
    // Worked out now, while [texts] still speaks the language it was made in.
    final plan = planNotifications(
      forest: forest,
      prefs: _prefs.read(),
      texts: texts,
      now: _now(),
    );
    return _run(() async {
      if (listEquals(plan, _planned)) return;
      // Asked once, the first time there is something to show.
      if (plan.isNotEmpty &&
          !_prefs.hasAskedPermission &&
          !await _notifications.isAllowed()) {
        await requestPermission();
      }
      await _notifications.replaceWaiting(plan, texts.kinds);
      _planned = plan;
    });
  }

  Future<void> cancelAll() => _run(() async {
    _planned = null;
    await _notifications.cancelAll();
  });

  Future<void> _run(Future<void> Function() action) {
    Future<void> safely() async {
      try {
        await action();
      } catch (error, stack) {
        // A phone that refuses a notification must not stop the app.
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'reminders',
          ),
        );
      }
    }

    final waiting = _queue;
    return _queue = waiting == null ? safely() : waiting.then((_) => safely());
  }
}
