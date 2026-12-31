import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/tree_layout.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Direction, folding and zoom.
class TreeToolbar extends StatelessWidget {
  const TreeToolbar({
    super.key,
    required this.direction,
    required this.anyOpen,
    required this.onDirection,
    required this.onFoldAll,
    required this.onZoomOut,
    required this.onZoomIn,
    required this.onFit,
  });

  final TreeDirection direction;
  final bool anyOpen;
  final VoidCallback onDirection;
  final VoidCallback onFoldAll;
  final VoidCallback onZoomOut;
  final VoidCallback onZoomIn;
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    final across = direction == TreeDirection.across;

    Widget tool(Widget icon, String key, VoidCallback onPressed) => IconButton(
      tooltip: context.tr(key),
      color: palette.ink,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      onPressed: onPressed,
      icon: icon,
    );

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            tool(
              RotatedBox(
                quarterTurns: across ? 1 : 0,
                child: const Icon(Icons.account_tree_outlined),
              ),
              across
                  ? LocaleKeys.grow_the_tree_downwards
                  : LocaleKeys.grow_the_tree_sideways,
              onDirection,
            ),
            tool(
              Icon(anyOpen ? Icons.unfold_less : Icons.unfold_more),
              anyOpen
                  ? LocaleKeys.collapse_all_branches
                  : LocaleKeys.expand_all_branches,
              onFoldAll,
            ),
            tool(const Icon(Icons.remove), LocaleKeys.zoom_out, onZoomOut),
            tool(const Icon(Icons.add), LocaleKeys.zoom_in, onZoomIn),
            tool(
              const Icon(Icons.fit_screen_outlined),
              LocaleKeys.fit_whole_tree,
              onFit,
            ),
          ],
        ),
      ),
    );
  }
}
