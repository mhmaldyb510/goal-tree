import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/widgets/step_checkbox.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../../../goals/presentation/goal_texts.dart';
import '../../../../goals/presentation/widgets/goals/tree_thumbnail.dart';
import '../../cubits/import_cubit.dart';
import '../../cubits/import_state.dart';

/// A goal that was read. Among several, it can be left out.
class FoundGoalRow extends StatelessWidget {
  const FoundGoalRow({super.key, required this.review, required this.goalId});

  final ImportReviewing review;
  final String goalId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final forest = review.forest;
    final isIn = !review.leftOut.contains(goalId);
    final canLeaveOut = review.hasManyGoals;
    final summary = forest.hasChildren(goalId)
        ? [
            context.stepCount(forest, goalId),
            context.percent(forest.progressOf(goalId)),
          ].join(context.tr(LocaleKeys.k_))
        : context.tr(LocaleKeys.no_steps_yet);

    return MergeSemantics(
      child: Semantics(
        checked: canLeaveOut ? isIn : null,
        child: InkWell(
          onTap: canLeaveOut
              ? () => context.read<ImportCubit>().toggleGoal(goalId)
              : null,
          child: Opacity(
            opacity: isIn ? 1 : 0.5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: TreeThumbnail(
                      forest: forest,
                      goalId: goalId,
                      size: const Size(76, 54),
                      dotRadius: 4,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          forest.node(goalId).title,
                          style: theme.textTheme.bodyStrong,
                        ),
                        Text(
                          summary,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canLeaveOut) ...[
                    const SizedBox(width: 12),
                    StepCheckbox(percent: 0, isDone: isIn),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
