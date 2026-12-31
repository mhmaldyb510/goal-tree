import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/load_failed.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubits/goals_cubit.dart';
import '../cubits/goals_state.dart';
import '../widgets/goals/goals_header.dart';
import '../widgets/goals/goals_list.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GoalsHeader(),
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
              GoalsLoaded(:final forest) => GoalsList(forest: forest),
            },
          ),
        ),
      ],
    );
  }
}
