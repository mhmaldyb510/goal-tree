import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/bottom_bar.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../tree/presentation/cubits/tree_view_cubit.dart';
import '../../data/models/goal_node.dart';
import '../cubits/goals_cubit.dart';
import '../cubits/goals_state.dart';
import '../goal_actions.dart';
import '../widgets/form/goal_text_fields.dart';
import '../widgets/form/priority_field.dart';

/// Creates or edits a goal or a step.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({
    super.key,
    this.editId,
    this.parentId,
    this.initialTitle = '',
  });

  /// The node being edited, or null to create one.
  final String? editId;

  /// Where a new step goes, or null for a new goal.
  final String? parentId;
  final String initialTitle;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  late final GoalNode? _editing;
  late final GoalNode? _parent;
  late final _title = TextEditingController(
    text: _editing?.title ?? widget.initialTitle,
  );
  late final _why = TextEditingController(text: _editing?.why);
  late final _description = TextEditingController(text: _editing?.description);
  late var _deadline = _editing?.deadline;
  late var _priority = _editing?.priority ?? NodePriority.medium;
  var _titleMissing = false;
  var _isSaving = false;

  bool get _isGoal =>
      _editing == null ? widget.parentId == null : _editing.isGoal;

  @override
  void initState() {
    super.initState();
    final state = context.read<GoalsCubit>().state;
    final forest = state is GoalsLoaded ? state.forest : null;
    _editing = forest?.find(widget.editId ?? '');
    _parent = forest?.find(widget.parentId ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _why.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _titleMissing = true);
      return;
    }
    if (_isSaving) return;
    _isSaving = true;
    final goals = context.read<GoalsCubit>();
    final router = GoRouter.of(context);
    final treeView = context.read<TreeViewCubit>();

    if (_editing case final node?) {
      await goals.edit(
        node.id,
        (current) => current.copyWith(
          title: _title.text.trim(),
          why: _why.text.trim(),
          description: _description.text.trim(),
          deadline: () => _deadline,
          priority: _priority,
        ),
      );
      router.pop();
      return;
    }
    final created = await goals.create(
      title: _title.text,
      parentId: widget.parentId,
      why: _why.text,
      description: _description.text,
      deadline: _deadline,
      priority: _priority,
    );
    if (created.isGoal) {
      router.pushReplacement(AppRoutes.tree(created.id));
    } else {
      // So the new step can be seen in the tree.
      treeView.unfold([created.parentId!]);
      router.pop(created.id);
    }
  }

  Future<void> _delete(GoalNode node) async {
    final router = GoRouter.of(context);
    final state = context.read<GoalsCubit>().state;
    if (state is! GoalsLoaded) return;
    final goalId = state.forest.goalOf(node.id).id;
    final treeView = context.read<TreeViewCubit>();

    await deleteWithUndo(context, node.id, title: node.title);
    router.go(AppRoutes.goals);
    if (node.parentId case final parent?) {
      // Open where it was, so the gap, or the step brought back, can be seen.
      treeView.unfold([parent]);
      router.push(AppRoutes.tree(goalId, select: parent));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final editing = _editing;

    return PageScaffold(
      header: ScreenHeader(
        title: context.tr(
          editing != null
              ? (_isGoal ? LocaleKeys.edit_goal : LocaleKeys.edit_step)
              : (_isGoal ? LocaleKeys.new_goal : LocaleKeys.add_a_step),
        ),
        trailing: RoundIconButton(
          icon: Icons.close_rounded,
          label: context.tr(LocaleKeys.cancel),
          onPressed: context.pop,
        ),
      ),
      bottomBar: BottomBar(
        child: FilledButton(
          onPressed: _save,
          child: Text(
            context.tr(
              editing != null
                  ? LocaleKeys.save_changes
                  : (_isGoal ? LocaleKeys.create_goal : LocaleKeys.add_step),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            editing != null
                ? context.tr(LocaleKeys.changes_show_in_your_tree_right_away)
                : _isGoal
                ? context.tr(LocaleKeys.start_big_youll_break_it_down_next)
                : context.tr(
                    LocaleKeys.under_title,
                    namedArgs: {'title': _parent?.title ?? ''},
                  ),
            style: theme.textTheme.bodyLarge!.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 16),
          GoalTextFields(
            title: _title,
            why: _why,
            description: _description,
            isGoal: _isGoal,
            titleError: _titleMissing
                ? context.tr(LocaleKeys.give_it_a_title_first)
                : null,
            onTitleChanged: (_) {
              if (_titleMissing) setState(() => _titleMissing = false);
            },
          ),
          const SizedBox(height: 16),
          FieldLabel(
            context.tr(LocaleKeys.deadline),
            note: context.tr(LocaleKeys.optional),
            child: DateField(
              value: _deadline,
              placeholder: context.tr(LocaleKeys.set_a_date),
              onChanged: (date) => setState(() => _deadline = date),
            ),
          ),
          const SizedBox(height: 16),
          PriorityField(
            value: _priority,
            onChanged: (value) => setState(() => _priority = value),
          ),
          // For a new goal, not a step.
          if (editing == null && _isGoal) ...[
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.pushReplacement(AppRoutes.import),
                child: Text(
                  context.tr(LocaleKeys.import_a_mermaid_file_instead),
                ),
              ),
            ),
          ],
          if (editing != null) ...[
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: palette.err),
                onPressed: () => _delete(editing),
                child: Text(
                  context.tr(
                    _isGoal
                        ? LocaleKeys.delete_goal_and_all_its_steps
                        : LocaleKeys.delete_this_step,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
