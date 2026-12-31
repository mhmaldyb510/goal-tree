import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/brand_mark.dart';
import '../../../../../generated/locale_keys.g.dart';

class GoalsEmpty extends StatelessWidget {
  const GoalsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 72, 12, 32),
      child: Column(
        children: [
          const BrandMark(size: 72),
          const SizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.what_do_you_want_your_life_to_look_like),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.name_your_first_goal_below),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge!.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}
