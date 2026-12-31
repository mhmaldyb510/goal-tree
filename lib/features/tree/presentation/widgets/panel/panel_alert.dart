import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';

class PanelAlert extends StatelessWidget {
  const PanelAlert({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 2, 10, 2),
      decoration: ShapeDecoration(
        color: palette.warn,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 14, color: palette.navy),
          const SizedBox(width: 6),
          Text(
            context.plural(LocaleKeys.quiet_n_days, days, name: 'n'),
            style: theme.textTheme.labelMedium!.copyWith(color: palette.navy),
          ),
        ],
      ),
    );
  }
}
