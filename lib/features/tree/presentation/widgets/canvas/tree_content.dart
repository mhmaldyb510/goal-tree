import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/tree_layout.dart';
import '../../../../goals/data/models/goal_forest.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../tree_scene.dart';
import 'card_check_button.dart';
import 'edges_painter.dart';
import 'fold_button.dart';
import 'tree_card.dart';
import 'unbounded_stack.dart';

/// Lines, reason, cards and their buttons, in the tree's own coordinates.
class TreeContent extends StatelessWidget {
  const TreeContent({
    super.key,
    required this.forest,
    required this.scene,
    required this.open,
    required this.selectedId,
    required this.onSelect,
    required this.onToggleDone,
    required this.onFold,
  });

  final GoalForest forest;
  final TreeScene scene;
  final Set<String> open;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onToggleDone;
  final ValueChanged<String> onFold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final across = scene.direction == TreeDirection.across;
    final rtl = scene.rightToLeft;
    final why = forest.node(scene.nodes.first.id).why;

    // Buttons are 48 across and straddle the edge of their card.
    Rect checkArea(Rect card) => across
        ? Rect.fromLTWH(
            rtl ? card.right - 24 : card.left - 24,
            card.center.dy - 24,
            48,
            48,
          )
        : Rect.fromLTWH(card.center.dx - 24, card.top - 24, 48, 48);
    Rect foldArea(Rect card) => across
        ? Rect.fromLTWH(
            rtl ? card.left - 24 : card.right - 24,
            card.center.dy - 24,
            48,
            48,
          )
        : Rect.fromLTWH(card.center.dx - 24, card.bottom - 24, 48, 48);

    return UnboundedStack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: EdgesPainter(scene, forest, palette)),
        ),
        Positioned.fromRect(
          rect: scene.why,
          child: Align(
            alignment: across
                ? (rtl ? Alignment.bottomRight : Alignment.bottomLeft)
                : Alignment.bottomCenter,
            child: Text(
              why,
              maxLines: across ? 5 : 3,
              overflow: TextOverflow.ellipsis,
              textAlign: across ? TextAlign.start : TextAlign.center,
              style: theme.textTheme.bodyLarge!.copyWith(color: palette.muted),
            ),
          ),
        ),
        for (final node in scene.nodes)
          Positioned.fromRect(
            key: ValueKey('card ${node.id}'),
            rect: node.rect,
            child: TreeCard(
              forest: forest,
              node: node,
              direction: scene.direction,
              isSelected: node.id == selectedId,
              onTap: () => onSelect(node.id),
            ),
          ),
        for (final node in scene.nodes.skip(1))
          Positioned.fromRect(
            key: ValueKey('check ${node.id}'),
            rect: checkArea(node.rect),
            child: CardCheckButton(
              title: forest.node(node.id).title,
              percent: forest.progressOf(node.id),
              isDone: forest.isDone(node.id),
              onTap: () => onToggleDone(node.id),
            ),
          ),
        for (final node in scene.nodes.skip(1))
          if (forest.hasChildren(node.id))
            Positioned.fromRect(
              key: ValueKey('fold ${node.id}'),
              rect: foldArea(node.rect),
              child: FoldButton(
                title: forest.node(node.id).title,
                isOpen: open.contains(node.id),
                hiddenSteps: forest.leavesOf(node.id).length,
                onTap: () => onFold(node.id),
              ),
            ),
      ],
    );
  }
}
