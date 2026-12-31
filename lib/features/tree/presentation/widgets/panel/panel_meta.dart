import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/data/models/goal_forest.dart';
import '../../../../goals/data/models/goal_node.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../../../goals/presentation/goal_texts.dart';
import 'panel_alert.dart';

/// Progress, date and priority in one line.
class PanelMeta extends StatelessWidget {
  const PanelMeta({super.key, required this.forest, required this.nodeId});

  final GoalForest forest;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final node = forest.node(nodeId);
    final percent = forest.progressOf(nodeId);
    final parts = [
      if (forest.isPaused(nodeId)) context.tr(LocaleKeys.paused),
      if (forest.hasChildren(nodeId))
        context.stepCount(forest, nodeId)
      else if (percent == 100)
        context.tr(LocaleKeys.done)
      else if (percent > 0)
        context.tr(
          LocaleKeys.p_done,
          namedArgs: {'p': context.percent(percent)},
        )
      else
        context.tr(LocaleKeys.not_started),
      if (node.deadline case final date?)
        context.tr(
          LocaleKeys.due_date_2,
          namedArgs: {'date': context.date(date)},
        ),
      context.tr(switch (node.priority) {
        NodePriority.low => LocaleKeys.low_priority,
        NodePriority.medium => LocaleKeys.medium_priority,
        NodePriority.high => LocaleKeys.high_priority,
      }),
    ];

    return Row(
      children: [
        if (forest.isStalled(nodeId)) ...[
          PanelAlert(days: forest.quietDaysOf(nodeId)),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            parts.join(context.tr(LocaleKeys.k_)),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.extension<AppPalette>()!.muted,
            ),
          ),
        ),
      ],
    );
  }
}
