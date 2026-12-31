import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../core/widgets/step_row.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import '../../goal_actions.dart';
import 'add_step_row.dart';

/// The steps directly under a node.
class StepsSection extends StatelessWidget {
  const StepsSection({super.key, required this.forest, required this.nodeId});

  final GoalForest forest;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final children = forest.childrenOf(nodeId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.steps)),
        CardList(
          children: [
            for (final step in children)
              StepRow(
                key: ValueKey(step.id),
                title: step.title,
                percent: forest.progressOf(step.id),
                isDone: forest.isDone(step.id),
                toggleLabel: context.tr(
                  forest.isDone(step.id)
                      ? LocaleKeys.mark_title_as_not_done
                      : LocaleKeys.mark_title_as_done,
                  namedArgs: {'title': step.title},
                ),
                onToggle: () => setDoneWithUndo(
                  context,
                  step.id,
                  done: !forest.isDone(step.id),
                ),
                onOpen: () => context.push(AppRoutes.node(step.id)),
              ),
            AddStepRow(
              label: context.tr(
                children.isEmpty
                    ? LocaleKeys.break_this_into_smaller_steps
                    : LocaleKeys.add_a_step,
              ),
              onTap: () => context.push(AppRoutes.addStep(nodeId)),
            ),
          ],
        ),
      ],
    );
  }
}
