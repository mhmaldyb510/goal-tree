import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';

class QuietPill extends StatelessWidget {
  const QuietPill({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Material(
      color: palette.warn,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: palette.navy,
                ),
                const SizedBox(width: 6),
                Text(
                  context.plural(LocaleKeys.n_quiet_branches, count, name: 'n'),
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: palette.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
