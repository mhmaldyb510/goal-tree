import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/bottom_bar.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../../../core/widgets/page_scaffold.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../../../../core/widgets/screen_header.dart';
import '../../../../../core/widgets/show_app_message.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/presentation/cubits/goals_cubit.dart';
import '../../cubits/import_cubit.dart';
import '../../cubits/import_state.dart';
import '../../mermaid_texts.dart';
import 'changes_section.dart';
import 'done_section.dart';
import 'found_goal_row.dart';
import 'join_choice.dart';
import 'problem_line.dart';

/// What was read, to be checked before it is added.
class ImportReviewView extends StatelessWidget {
  const ImportReviewView({super.key, required this.review});

  final ImportReviewing review;

  String _source(BuildContext context) {
    final draft = review.draft;
    final from = review.fileName.isEmpty
        ? context.tr(LocaleKeys.in_the_text_you_pasted)
        : context.tr(LocaleKeys.in_file, namedArgs: {'file': review.fileName});
    if (draft.chartCount > 1) {
      return from +
          context.counted(
            LocaleKeys.under_n_separate_headers,
            draft.chartCount,
          );
    }
    return review.hasManyGoals
        ? from + context.tr(LocaleKeys.each_with_its_own_top_box)
        : from;
  }

  String _action(BuildContext context) {
    final count = review.chosenIds.length;
    if (count == 0) return context.tr(LocaleKeys.choose_a_goal_to_import);
    return review.joins
        ? context.tr(LocaleKeys.import_as_one_goal)
        : context.counted(LocaleKeys.import_n_goals, count);
  }

  Future<void> _add(BuildContext context) async {
    final chosen = context.read<ImportCubit>().confirm();
    if (chosen == null) return;
    final goals = context.read<GoalsCubit>();
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final (:nodes, :joinAs) = chosen;
    final titles = joinAs != null
        ? [joinAs]
        : [
            for (final node in nodes)
              if (node.parentId == null) node.title,
          ];
    // Put into words now, as this screen is gone by the time they show.
    final message = titles.length == 1
        ? context.tr(
            LocaleKeys.imported_title,
            namedArgs: {'title': titles.single},
          )
        : context.counted(LocaleKeys.imported_n_goals, titles.length);

    final added = await goals.addTrees(nodes, joinAs: joinAs);
    router.go(AppRoutes.goals);
    if (titles.length == 1) {
      router.push(AppRoutes.tree(added.firstWhere((node) => node.isGoal).id));
    }
    showAppMessage(
      messenger,
      message,
      isSuccess: true,
      onUndo: () => goals.discard(added),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;

    return PageScaffold(
      header: ScreenHeader(
        leading: RoundIconButton(
          icon: Icons.arrow_back_rounded,
          label: context.tr(LocaleKeys.back),
          onPressed: context.read<ImportCubit>().backToText,
        ),
        title: context.counted(
          LocaleKeys.n_goals_found,
          review.draft.rootIds.length,
        ),
      ),
      bottomBar: BottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (review.problem case final problem?) ...[
              ProblemLine(context.importProblem(problem)),
              const SizedBox(height: 10),
            ],
            FilledButton(
              onPressed: () => _add(context),
              child: Text(_action(context)),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            _source(context),
            style: theme.textTheme.bodyLarge!.copyWith(color: muted),
          ),
          const SizedBox(height: 12),
          if (review.hasManyGoals) ...[
            JoinChoice(review: review),
            const SizedBox(height: 12),
          ],
          CardList(
            children: [
              for (final id in review.draft.rootIds)
                FoundGoalRow(review: review, goalId: id),
            ],
          ),
          DoneSection(review: review),
          if (review.draft.notices.isNotEmpty)
            ChangesSection(notices: review.draft.notices),
        ],
      ),
    );
  }
}
