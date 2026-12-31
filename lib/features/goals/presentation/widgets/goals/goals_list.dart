import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import 'goal_row.dart';
import 'goals_empty.dart';
import 'hero_goal_card.dart';
import 'quote_row.dart';
import 'up_next_section.dart';

class GoalsList extends StatelessWidget {
  const GoalsList({super.key, required this.forest});

  final GoalForest forest;

  @override
  Widget build(BuildContext context) {
    final goals = forest.goals;
    void open(String id) => context.push(AppRoutes.tree(id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (goals.isEmpty)
          const GoalsEmpty()
        else ...[
          HeroGoalCard(
            forest: forest,
            goalId: goals.first.id,
            onOpen: () => open(goals.first.id),
          ),
          if (goals.length > 1) ...[
            const SizedBox(height: 12),
            CardList(
              children: [
                for (final goal in goals.skip(1))
                  GoalRow(
                    forest: forest,
                    goalId: goal.id,
                    onOpen: () => open(goal.id),
                  ),
              ],
            ),
          ],
        ],
        if (forest.upNext.isNotEmpty) ...[
          const SizedBox(height: 24),
          UpNextSection(forest: forest),
        ],
        const SizedBox(height: 24),
        QuoteRow(goalTitles: [for (final goal in goals) goal.title]),
      ],
    );
  }
}
