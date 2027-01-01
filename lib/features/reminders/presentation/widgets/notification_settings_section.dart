import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_formats.dart';
import '../../../../core/widgets/card_list.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/switch_row.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import '../../../goals/presentation/cubits/goals_state.dart';
import '../../../settings/presentation/widgets/settings_row.dart';
import '../../data/repositories/reminder_planner.dart';
import '../cubits/reminder_settings_cubit.dart';
import '../reminder_words.dart';

/// The notifications part of Settings.
class NotificationSettingsSection extends StatelessWidget {
  const NotificationSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReminderSettingsCubit>();
    final settings = cubit.state;
    final goals = context.watch<GoalsCubit>().state;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.notifications)),
        CardList(
          children: [
            SwitchRow(
              title: context.tr(LocaleKeys.allow_notifications),
              value: settings.isOn,
              onChanged: (on) {
                if (!on) return cubit.turnOff();
                final messenger = ScaffoldMessenger.of(context);
                context.turnNotificationsOn(
                  cubit.turnOn,
                  (message) =>
                      messenger.showSnackBar(SnackBar(content: Text(message))),
                );
              },
            ),
            if (settings.isOn) ...[
              SettingsRow(
                title: context.tr(LocaleKeys.reminder_times),
                value: context.counted(
                  LocaleKeys.n_goals,
                  goals is GoalsLoaded ? remindedGoals(goals.forest).length : 0,
                ),
                onTap: () => context.go(AppRoutes.reminders),
              ),
              SwitchRow(
                title: context.tr(LocaleKeys.when_a_branch_goes_quiet),
                value: settings.prefs.quietAlert,
                onChanged: (on) =>
                    cubit.change(settings.prefs.copyWith(quietAlert: on)),
              ),
            ],
          ],
        ),
        if (!settings.isOn)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.tr(LocaleKeys.you_wont_get_reminders_quotes_or_alerts),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.extension<AppPalette>()!.muted,
              ),
            ),
          ),
      ],
    );
  }
}
