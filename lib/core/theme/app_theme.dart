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

  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: 1.5),
  );
  const buttonSize = Size(48, 48);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 22);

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
    splashFactory: InkRipple.splashFactory,
    sliderTheme: SliderThemeData(
      activeTrackColor: p.link,
      inactiveTrackColor: p.sheet,
      thumbColor: p.link,
      trackHeight: 6,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.link),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: p.sheet,
      isDense: true,
      contentPadding: const EdgeInsets.all(14),
      hintStyle: textTheme.bodyLarge!.copyWith(color: p.muted),
      enabledBorder: fieldBorder(p.border),
      focusedBorder: fieldBorder(p.link),
      errorBorder: fieldBorder(p.err),
      focusedErrorBorder: fieldBorder(p.err),
      errorStyle: textTheme.labelMedium!.copyWith(color: p.err),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.fill,
        foregroundColor: p.onFill,
        textStyle: textTheme.labelLarge,
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: rounded,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        textStyle: textTheme.labelLarge,
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: rounded,
        side: BorderSide(color: p.border, width: 1.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.link,
        textStyle: textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        shape: rounded,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      titleTextStyle: textTheme.titleLarge!.copyWith(color: p.ink),
      contentTextStyle: textTheme.bodyMedium!.copyWith(color: p.ink),
    ),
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
