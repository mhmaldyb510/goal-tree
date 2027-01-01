import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/switch_row.dart';
import '../../../goals/data/models/goal_node.dart';
import '../../../goals/data/models/node_reminder.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import 'frequency_field.dart';
import 'time_field.dart';

/// One goal's reminder: on or off, how often and when.
class GoalReminderTile extends StatelessWidget {
  const GoalReminderTile({super.key, required this.goal});

  final GoalNode goal;

  @override
  Widget build(BuildContext context) {
    final reminder = goal.reminder ?? const NodeReminder();
    void save(NodeReminder next) =>
        context.read<GoalsCubit>().setReminder(goal.id, next);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchRow(
          title: goal.title,
          value: reminder.enabled,
          onChanged: (on) => save(reminder.copyWith(enabled: on)),
        ),
        if (reminder.enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: FrequencyField(
                    value: reminder.frequency,
                    onChanged: (frequency) =>
                        save(reminder.copyWith(frequency: frequency)),
                  ),
                ),
                const SizedBox(width: 10),
                TimeField(
                  hour: reminder.hour,
                  minute: reminder.minute,
                  onChanged: (time) => save(
                    reminder.copyWith(hour: time.hour, minute: time.minute),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
