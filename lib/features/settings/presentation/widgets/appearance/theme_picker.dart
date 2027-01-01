import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/appearance.dart';
import '../../cubits/appearance_cubit.dart';
import 'theme_option.dart';
import 'theme_preview_painter.dart';

/// Light, Dark, Black and Auto, each drawn in the chosen color.
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key, required this.appearance});

  final Appearance appearance;

  @override
  Widget build(BuildContext context) {
    AppPalette look(PaletteMode mode) =>
        AppPalette.fromSeed(appearance.color, mode);
    final light = look(PaletteMode.light);
    final dark = look(PaletteMode.dark);
    final black = look(PaletteMode.black);
    final night = appearance.lastDark == ThemeChoice.black ? black : dark;
    final options = [
      (
        ThemeChoice.light,
        LocaleKeys.light,
        ThemePreviewPainter(palette: light),
      ),
      (ThemeChoice.dark, LocaleKeys.dark, ThemePreviewPainter(palette: dark)),
      (
        ThemeChoice.black,
        LocaleKeys.black,
        ThemePreviewPainter(palette: black),
      ),
      (
        ThemeChoice.auto,
        LocaleKeys.auto,
        ThemePreviewPainter(palette: light, night: night),
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, (choice, title, preview)) in options.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: ThemeOption(
              title: context.tr(title),
              preview: preview,
              isPicked: appearance.theme == choice,
              onTap: () => context.read<AppearanceCubit>().choose(choice),
            ),
          ),
        ],
      ],
    );
  }
}
