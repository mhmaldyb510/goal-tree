import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubits/goals_cubit.dart';
import '../cubits/goals_state.dart';
import '../widgets/detail/detail_heading.dart';
import '../widgets/detail/detail_top_bar.dart';
import '../widgets/detail/done_button.dart';
import '../widgets/detail/links_section.dart';
import '../widgets/detail/notes_field.dart';
import '../widgets/detail/progress_section.dart';
import '../widgets/detail/steps_section.dart';
import '../widgets/form/priority_field.dart';

/// Everything about one goal or step, saved as it is changed.
class NodeDetailScreen extends StatelessWidget {
  const NodeDetailScreen({super.key, required this.nodeId});

  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GoalsCubit>().state;
    final forest = state is GoalsLoaded ? state.forest : null;
    final node = forest?.find(nodeId);

    if (forest == null || node == null) {
      // Deleted, or not read yet.
      return PageScaffold(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: RoundIconButton(
              icon: Icons.close_rounded,
              label: context.tr(LocaleKeys.close),
              onPressed: () => context.go(AppRoutes.goals),
            ),
          ),
        ),
        body: const SizedBox.shrink(),
      );
    }

    final goals = context.read<GoalsCubit>();
    final why = forest.goalOf(nodeId).why;

    return PageScaffold(
      header: DetailTopBar(goalId: forest.goalOf(nodeId).id, nodeId: nodeId),
      bottomBar: DoneButton(forest: forest, nodeId: nodeId),
      body: ListView(
        // A different node gets fresh fields.
        key: ValueKey(nodeId),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          DetailHeading(forest: forest, nodeId: nodeId),
          const SizedBox(height: 18),
          ProgressSection(forest: forest, nodeId: nodeId),
          const SizedBox(height: 24),
          StepsSection(forest: forest, nodeId: nodeId),
          const SizedBox(height: 24),
          FieldLabel(
            context.tr(LocaleKeys.deadline),
            child: DateField(
              value: node.deadline,
              placeholder: context.tr(LocaleKeys.set_a_date),
              onChanged: (date) =>
                  goals.edit(nodeId, (n) => n.copyWith(deadline: () => date)),
            ),
          ),
          const SizedBox(height: 16),
          PriorityField(
            value: node.priority,
            onChanged: (value) =>
                goals.edit(nodeId, (n) => n.copyWith(priority: value)),
          ),
          const SizedBox(height: 16),
          NotesField(
            notes: node.notes,
            onChanged: (text) =>
                goals.edit(nodeId, (n) => n.copyWith(notes: text)),
          ),
          const SizedBox(height: 16),
          LinksSection(
            links: node.links,
            onAdd: (link) => goals.edit(
              nodeId,
              (n) => n.copyWith(links: [...n.links, link]),
            ),
          ),
          if (why.isNotEmpty) ...[
            const Divider(height: 45),
            SectionTitle(context.tr(LocaleKeys.why_im_doing_this)),
            Text(why),
          ],
        ],
      ),
    );
  }
}
