import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/progress_bar.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import '../../cubits/goals_cubit.dart';
import '../../goal_texts.dart';
import 'progress_slider.dart';
import 'quiet_notice.dart';

/// A slider on a single step, a bar on a branch.
class ProgressSection extends StatelessWidget {
  const ProgressSection({
    super.key,
    required this.forest,
    required this.nodeId,
  });

  final GoalForest forest;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final strong = Theme.of(context).textTheme.bodyStrong;
    final percent = forest.progressOf(nodeId);
    final isBranch = forest.hasChildren(nodeId);
    final summary = isBranch
        ? '${context.stepCount(forest, nodeId)}'
              '${context.tr(LocaleKeys.k_)}${context.percent(percent)}'
        : context.percent(percent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(context.tr(LocaleKeys.progress), style: strong),
              ),
              const SizedBox(width: 12),
              Text(summary, style: strong),
            ],
          ),
        ),
        if (isBranch)
          ProgressBar(percent: percent)
        else
          ProgressSlider(
            key: ValueKey(nodeId),
            percent: percent,
            onChanged: (value) => context.read<GoalsCubit>().edit(
              nodeId,
              (node) => node.copyWith(progress: value),
            ),
          ),
        if (forest.isStalled(nodeId)) ...[
          const SizedBox(height: 18),
          QuietNotice(days: forest.quietDaysOf(nodeId)),
        ],
      ],
    );
  }
}
