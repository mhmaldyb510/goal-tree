import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/data/models/goal_forest.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../../../goals/presentation/goal_actions.dart';
import 'panel_button.dart';

/// The goal offers a sub-goal, editing and export; a step offers ticking, a step under
/// it and its details.
class PanelActions extends StatelessWidget {
  const PanelActions({
    super.key,
    required this.forest,
    required this.nodeId,
    required this.onAddStep,
  });

  final GoalForest forest;
  final String nodeId;
  final VoidCallback onAddStep;

  @override
  Widget build(BuildContext context) {
    final isGoal = forest.node(nodeId).isGoal;
    final isDone = forest.isDone(nodeId);
    final buttons = isGoal
        ? [
            PanelButton(
              label: context.tr(LocaleKeys.add_a_sub_goal),
              isMain: true,
              onPressed: onAddStep,
            ),
            PanelButton(
              label: context.tr(LocaleKeys.edit),
              onPressed: () => context.push(AppRoutes.editNode(nodeId)),
            ),
            PanelButton(
              label: context.tr(LocaleKeys.k_export),
              onPressed: () => context.push(AppRoutes.export(nodeId)),
            ),
          ]
        : [
            PanelButton(
              label: context.tr(
                isDone ? LocaleKeys.mark_not_done : LocaleKeys.mark_done,
              ),
              isMain: true,
              onPressed: () => setDoneWithUndo(context, nodeId, done: !isDone),
            ),
            PanelButton(
              label: context.tr(LocaleKeys.add_step),
              onPressed: onAddStep,
            ),
            PanelButton(
              label: context.tr(LocaleKeys.details),
              onPressed: () => context.push(AppRoutes.node(nodeId)),
            ),
          ];

    return Row(
      children: [
        for (final (index, button) in buttons.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: button),
        ],
      ],
    );
  }
}
