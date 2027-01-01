import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_formats.dart';
import '../../../../core/utils/app_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/data/models/goal_forest.dart';
import '../../../goals/data/models/node_reminder.dart';
import '../../data/repositories/reminder_planner.dart';
import '../cubits/reminder_settings_cubit.dart';
import '../reminder_words.dart';

/// What the next reminder will look like, or why there will be none.
class PreviewCard extends StatelessWidget {
  const PreviewCard({super.key, required this.forest});

  final GoalForest forest;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReminderSettingsCubit>().state;
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final muted = theme.textTheme.bodyMedium!.copyWith(color: palette.muted);
    final goal = settings.isOn ? remindedGoals(forest).firstOrNull : null;

    final List<Widget> lines;
    if (goal == null) {
      lines = [
        Text(
          context.tr(
            settings.isOn
                ? LocaleKeys.every_goals_reminder_is_off
                : LocaleKeys.notifications_are_off,
          ),
          style: theme.textTheme.bodyStrong,
        ),
        if (!settings.isOn) ...[
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => context.turnNotificationsOn(
              context.read<ReminderSettingsCubit>().turnOn,
              (message) =>
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(message))),
            ),
            child: Text(context.tr(LocaleKeys.turn_on_notifications)),
          ),
        ],
      ];
    } else {
      final reminder = goal.reminder ?? const NodeReminder();
      final content = reminderContent(
        forest,
        goal,
        settings.prefs,
        context.reminderTexts(),
      );
      lines = [
        Text(
          context.tr(
            LocaleKeys.when_at_time,
            namedArgs: {
              'when': context.frequencyName(reminder.frequency),
              'time': context.time(reminder.hour, reminder.minute),
            },
          ),
          style: theme.textTheme.labelMedium!.copyWith(color: palette.link),
        ),
        const SizedBox(height: 8),
        Text(content.step, style: theme.textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(content.goal, style: muted),
        if (content.why.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(content.why, style: theme.textTheme.bodyLarge),
        ],
        if (content.quote.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(content.quote, style: muted),
        ],
      ];
    }

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: lines,
        ),
      ),
    );
  }
}
