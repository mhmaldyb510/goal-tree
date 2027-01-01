import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../core/utils/app_formats.dart';
import '../../../generated/locale_keys.g.dart';
import '../../goals/data/models/goal_rules.dart';
import '../../goals/data/models/node_reminder.dart';
import '../../goals/presentation/widgets/goals/quote_row.dart';
import '../data/models/planned_notification.dart';
import '../data/models/reminder_texts.dart';

extension ReminderWords on BuildContext {
  ReminderTexts reminderTexts() => ReminderTexts(
    firstStep: tr(LocaleKeys.add_your_first_step),
    nextStepFor: (goal) =>
        tr(LocaleKeys.next_step_for_goal, namedArgs: {'goal': goal}),
    goneQuiet: (title) => counted(
      LocaleKeys.title_quiet_for_n_days,
      stallDays,
      namedArgs: {'title': title},
    ),
    quotes: [for (final (quote, _) in QuoteRow.proverbs) tr(quote)],
    kinds: {
      NotificationKind.reminder: tr(LocaleKeys.reminders),
      NotificationKind.quiet: tr(LocaleKeys.when_a_branch_goes_quiet),
    },
  );

  String frequencyName(ReminderFrequency frequency) => tr(switch (frequency) {
    ReminderFrequency.everyDay => LocaleKeys.every_day,
    ReminderFrequency.weekdays => LocaleKeys.weekdays,
    ReminderFrequency.everySunday => LocaleKeys.every_sunday,
  });

  /// Switches notifications on, and says so if the phone will not have it.
  Future<void> turnNotificationsOn(
    Future<bool> Function() turnOn,
    void Function(String message) say,
  ) async {
    final message = tr(LocaleKeys.turn_on_notifications_in_your_phones_sett);
    if (!await turnOn()) say(message);
  }
}
