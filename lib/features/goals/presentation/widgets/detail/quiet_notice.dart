import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';

class QuietNotice extends StatelessWidget {
  const QuietNotice({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final quiet = context.counted(LocaleKeys.quiet_for_n_days_2, days);
    final advice = context.tr(
      LocaleKeys.finish_one_small_step_to_get_it_moving_a,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.warn,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: palette.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$quiet $advice',
              style: theme.textTheme.labelMedium!.copyWith(color: palette.navy),
            ),
          ),
        ],
      ),
    );
  }
}
