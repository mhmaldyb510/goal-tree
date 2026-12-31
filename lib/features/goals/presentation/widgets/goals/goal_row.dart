import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/quiet_badge.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import '../../goal_texts.dart';
import 'tree_thumbnail.dart';

/// A goal other than the first, as one row.
class GoalRow extends StatelessWidget {
  const GoalRow({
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
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final strong = theme.textTheme.bodyStrong;
    final warning = context.quietWarning(forest, goalId);

    return InkWell(
      onTap: onOpen,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 78),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                    Text(forest.node(goalId).title, style: strong),
                    if (warning != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: QuietBadge(warning),
                      )
                    else
                      Text(
                        context.stepCount(forest, goalId),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: palette.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(context.percent(forest.progressOf(goalId)), style: strong),
            ],
          ),
        ),
      ),
    );
  }
}
