import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/round_icon_button.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubits/appearance.dart';
import '../cubits/appearance_cubit.dart';

/// Switches between light and the last dark theme used.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lastDark = context.select(
      (AppearanceCubit cubit) => cubit.state.lastDark,
    );

    return RoundIconButton(
      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      label: context.tr(
        isDark
            ? LocaleKeys.switch_to_light
            : lastDark == ThemeChoice.black
            ? LocaleKeys.switch_to_black
            : LocaleKeys.switch_to_dark,
      ),
      onPressed: () =>
          context.read<AppearanceCubit>().toggle(isDarkNow: isDark),
    );
  }
}
