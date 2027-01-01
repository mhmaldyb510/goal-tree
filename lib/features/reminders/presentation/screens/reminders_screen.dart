import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import '../../../goals/presentation/cubits/goals_state.dart';
import '../widgets/reminder_list.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: context.tr(LocaleKeys.reminders)),
        Expanded(
          child: BlocBuilder<GoalsCubit, GoalsState>(
            builder: (context, state) => switch (state) {
              GoalsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              GoalsFailed() => LoadFailed(
                message: context.tr(LocaleKeys.your_goals_could_not_be_loaded),
                retryLabel: context.tr(LocaleKeys.try_again),
                onRetry: context.read<GoalsCubit>().load,
              ),
              GoalsLoaded(:final forest) => ReminderList(forest: forest),
            },
          ),
        ),
      ],
    );
  }
}
