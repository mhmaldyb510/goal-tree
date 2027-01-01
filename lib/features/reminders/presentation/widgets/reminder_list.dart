import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/card_list.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/switch_row.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/data/models/goal_forest.dart';
import '../cubits/reminder_settings_cubit.dart';
import 'goal_reminder_tile.dart';
import 'preview_card.dart';

class ReminderList extends StatelessWidget {
  const ReminderList({super.key, required this.forest});

  final GoalForest forest;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReminderSettingsCubit>();
    final prefs = cubit.state.prefs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        PreviewCard(forest: forest),
        if (forest.goals.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionTitle(context.tr(LocaleKeys.when_to_remind_me)),
          CardList(
            children: [
              for (final goal in forest.goals)
                GoalReminderTile(key: ValueKey(goal.id), goal: goal),
            ],
          ),
        ],
        const SizedBox(height: 24),
        SectionTitle(context.tr(LocaleKeys.what_to_include)),
        CardList(
          children: [
            SwitchRow(
              title: context.tr(LocaleKeys.my_reason_for_the_goal),
              value: prefs.includeReason,
              onChanged: (on) =>
                  cubit.change(prefs.copyWith(includeReason: on)),
            ),
            SwitchRow(
              title: context.tr(LocaleKeys.a_motivational_quote),
              value: prefs.includeQuote,
              onChanged: (on) => cubit.change(prefs.copyWith(includeQuote: on)),
            ),
          ],
        ),
      ],
    );
  }
}
