import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/progress_bar.dart';
import '../../../../../core/widgets/quiet_badge.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import '../../goal_texts.dart';
import 'tree_thumbnail.dart';

/// The first goal, shown large with its tree and reason.
class HeroGoalCard extends StatelessWidget {
  const HeroGoalCard({
    super.key,
    required this.forest,
    required this.goalId,
    required this.onOpen,
  });

  final GoalForest forest;
  final String goalId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final goal = forest.node(goalId);
    final percent = forest.progressOf(goalId);
    final warning = context.quietWarning(forest, goalId);
    final strong = textTheme.bodyStrong;

    return AppCard(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: context.tr(
                LocaleKeys.tree_of_title,
                namedArgs: {'title': goal.title},
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => TreeThumbnail(
                  forest: forest,
                  goalId: goalId,
                  size: Size(constraints.maxWidth, 138),
                  dotRadius: 7,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(goal.title, style: textTheme.titleMedium),
            if (goal.why.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(goal.why),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.stepCount(forest, goalId),
                      style: strong,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(context.percent(percent), style: strong),
                ],
              ),
            ),
            ProgressBar(percent: percent),
            if (warning != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: QuietBadge(warning),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
