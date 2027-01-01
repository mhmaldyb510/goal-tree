import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/tree_layout/tree_layout.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/appearance.dart';
import '../../cubits/appearance_cubit.dart';
import '../choice_row.dart';
import 'color_picker.dart';
import 'theme_picker.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = context.watch<AppearanceCubit>().state;
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final gap = Divider(height: 28, thickness: 1, color: palette.line);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.appearance)),
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThemePicker(appearance: appearance),
                if (appearance.theme == ThemeChoice.black)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      context.tr(
                        LocaleKeys.saves_power_on_phones_with_an_oled_scree,
                      ),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ),
                gap,
                ColorPicker(color: appearance.color),
                gap,
                ChoiceRow<TreeDirection>(
                  title: context.tr(LocaleKeys.tree_grows),
                  options: {
                    TreeDirection.down: context.tr(LocaleKeys.down),
                    TreeDirection.across: context.tr(LocaleKeys.across),
                  },
                  selected: appearance.treeDirection,
                  onSelected: context.read<AppearanceCubit>().grow,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
