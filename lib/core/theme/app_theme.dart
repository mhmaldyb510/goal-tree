import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import 'app_palette.dart';

ThemeData buildAppTheme(
  PaletteMode mode, {
  required bool isArabic,
  int seed = AppColors.brand,
}) {
  final p = AppPalette.fromSeed(seed, mode);
  final brightness = mode == PaletteMode.light
      ? Brightness.light
      : Brightness.dark;
  final textTheme = AppStyles.textTheme(ink: p.ink, isArabic: isArabic);

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: p.fill,
      onPrimary: p.onFill,
      secondary: p.link,
      onSecondary: p.bg,
      error: p.err,
      onError: p.onErr,
      surface: p.surface,
      onSurface: p.ink,
      outline: p.border,
      outlineVariant: p.line,
    ),
    textTheme: textTheme,
    extensions: [p],
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.toast,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      contentTextStyle: textTheme.labelMedium,
      actionTextColor: p.link,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.border),
      ),
    ),
  );
}
