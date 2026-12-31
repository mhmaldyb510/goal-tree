import 'package:material_ui/material_ui.dart';

/// Every text style in the app. Colours are passed in from the theme.
abstract final class AppStyles {
  static const headingFamily = 'ArchivoBlack';

  /// Arabic has no glyphs in Archivo Black.
  static const headingFallback = ['Alexandria'];
  static const codeFamily = 'JetBrainsMono';

  /// Arabic letters need taller lines.
  static const arabicLineFactor = 1.22;

  static TextTheme textTheme({required Color ink, required bool isArabic}) {
    final tall = isArabic ? arabicLineFactor : 1.0;

    TextStyle heading(double size, double height) => TextStyle(
      fontFamily: headingFamily,
      fontFamilyFallback: headingFallback,
      fontWeight: FontWeight.w800,
      fontVariations: const [FontVariation.weight(800)],
      fontSize: size,
      height: height * tall,
      color: ink,
    );

    TextStyle body(double size, double height, FontWeight weight) => TextStyle(
      fontSize: size,
      height: height,
      fontWeight: weight,
      color: ink,
      letterSpacing: 0,
    );

    return TextTheme(
      headlineMedium: heading(30, 1),
      titleLarge: heading(20, 1.25),
      titleMedium: heading(16, 1.25),
      bodyLarge: body(16, 1.4, FontWeight.w400),
      bodyMedium: body(14, 20 / 14, FontWeight.w400),
      labelLarge: body(16, 20 / 16, FontWeight.w700),
      labelMedium: body(14, 20 / 14, FontWeight.w600),
    );
  }
}
