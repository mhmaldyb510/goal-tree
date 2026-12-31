import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/tree_layout.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/data/models/goal_forest.dart';
import '../../../../goals/data/models/goal_rules.dart';
import '../../../../goals/presentation/goal_texts.dart';
import 'card_label.dart';
import 'card_note.dart';
import 'card_style.dart';
import 'dashed_border_painter.dart';

/// One node of the tree.
class TreeCard extends StatelessWidget {
  const TreeCard({
    super.key,
    required this.forest,
    required this.node,
    required this.direction,
    required this.isSelected,
    required this.onTap,
  });

  final GoalForest forest;
  final PlacedNode node;
  final TreeDirection direction;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final data = forest.node(node.id);
    final isGoal = node.depth == 0;
    final across = direction == TreeDirection.across;
    final hasSteps = forest.hasChildren(node.id);
    final isStalled = forest.isStalled(node.id);
    final style = CardStyle(
      palette,
      isGoal: isGoal,
      hasSteps: hasSteps,
      isDone: forest.isDone(node.id),
      isStalled: isStalled,
      isInStalledBranch: forest.isInStalledBranch(node.id),
    );
    // Room for the fold button, and for the tick box on a sideways card.
    final clearEnd = hasSteps ? 18.0 : 6.0;
    final padding = isGoal
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 6)
        : across
        ? EdgeInsetsDirectional.fromSTEB(20, 6, clearEnd, 6)
        : EdgeInsets.fromLTRB(2, 16, 2, clearEnd);
    final centred = isGoal || !across;
    final textTheme = theme.textTheme;
    final titleStyle = isGoal
        ? (across ? textTheme.treeRootAcross : textTheme.titleLarge!)
        : (hasSteps ? textTheme.bodyStrong : textTheme.bodyLarge!).copyWith(
            decoration: forest.isDone(node.id)
                ? TextDecoration.lineThrough
                : null,
          );
    final note = isGoal
        ? [
            context.percent(forest.progressOf(node.id)),
            if (!across) context.stepCount(forest, node.id),
          ].join(context.tr(LocaleKeys.k_))
        : isStalled
        ? context.plural(
            LocaleKeys.quiet_n_days,
            forest.quietDaysOf(node.id),
            name: 'n',
          )
        : null;
    final radius = BorderRadius.circular(style.radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (isSelected) ...[
            BoxShadow(color: palette.link, spreadRadius: 5),
            BoxShadow(color: theme.scaffoldBackgroundColor, spreadRadius: 2),
          ],
        ],
      ),
      child: CustomPaint(
        foregroundPainter: style.isDashed
            ? DashedBorderPainter(style.border, style.borderWidth, style.radius)
            : null,
        child: Material(
          color: style.background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: style.isDashed
                ? BorderSide.none
                : BorderSide(color: style.border, width: style.borderWidth),
          ),
          child: Semantics(
            button: true,
            selected: isSelected,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: padding,
                child: CardLabel(
                  title: data.title,
                  style: titleStyle.copyWith(
                    color: style.foreground,
                    height: 1.18,
                  ),
                  isCentred: centred,
                  note: note == null
                      ? null
                      : CardNote(
                          text: note,
                          color: isGoal ? palette.rootNote : palette.navy,
                          isWarning: !isGoal,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
