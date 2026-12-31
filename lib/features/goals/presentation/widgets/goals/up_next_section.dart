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

/// One next step for each goal, ready to tick off.
class UpNextSection extends StatelessWidget {
  const UpNextSection({super.key, required this.forest});

  final GoalForest forest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.up_next)),
        CardList(
          children: [
            for (final (:goal, :step) in forest.upNext)
              StepRow(
                key: ValueKey(step.id),
                title: step.title,
                subtitle: goal.title,
                percent: step.progress,
                isDone: false,
                toggleLabel: context.tr(
                  LocaleKeys.mark_title_as_done,
                  namedArgs: {'title': step.title},
                ),
                onToggle: () => setDoneWithUndo(context, step.id, done: true),
                onOpen: () => context.push(AppRoutes.node(step.id)),
              ),
          ],
        ),
      ],
    );
  }
}
