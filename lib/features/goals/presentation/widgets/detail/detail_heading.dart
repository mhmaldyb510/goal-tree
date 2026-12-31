import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_forest.dart';

/// Where the node sits, its title and its description.
class DetailHeading extends StatelessWidget {
  const DetailHeading({super.key, required this.forest, required this.nodeId});

  final GoalForest forest;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final node = forest.node(nodeId);
    final parents = forest.lineageOf(nodeId).skip(1).toList().reversed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          parents.isEmpty
              ? context.tr(LocaleKeys.goal)
              : parents.map((parent) => parent.title).join(' / '),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.extension<AppPalette>()!.muted,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(node.title, style: theme.textTheme.headlineMedium),
        ),
        if (node.description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(node.description),
        ],
      ],
    );
  }
}
