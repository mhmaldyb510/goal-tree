import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../goals/data/models/goal_forest.dart';
import 'panel_actions.dart';
import 'panel_meta.dart';

/// What is picked in the tree, and what can be done with it.
class TreePanel extends StatelessWidget {
  const TreePanel({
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
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Material(
      color: palette.sheet,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Transform.rotate(
                  angle: -0.07,
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                forest.node(nodeId).title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              PanelMeta(forest: forest, nodeId: nodeId),
              const SizedBox(height: 12),
              PanelActions(
                forest: forest,
                nodeId: nodeId,
                onAddStep: onAddStep,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
