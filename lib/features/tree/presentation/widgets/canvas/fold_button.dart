import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Shows or hides a branch. Folded, it says how many steps are inside.
class FoldButton extends StatelessWidget {
  const FoldButton({
    super.key,
    required this.title,
    required this.isOpen,
    required this.hiddenSteps,
    required this.onTap,
  });

  final String title;
  final bool isOpen;
  final int hiddenSteps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Semantics(
      button: true,
      expanded: isOpen,
      label: context.tr(
        isOpen
            ? LocaleKeys.hide_the_steps_in_title
            : LocaleKeys.show_the_steps_in_title,
        namedArgs: {'title': title},
      ),
      child: InkResponse(
        onTap: onTap,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(minWidth: 30),
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: isOpen ? palette.surface : palette.sheet,
              border: Border.all(color: palette.border, width: 1.5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                isOpen ? '−' : '+$hiddenSteps',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.labelMedium!.copyWith(height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
