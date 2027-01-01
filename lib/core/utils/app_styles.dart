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

/// Variations on the base styles.
extension AppTextVariants on TextTheme {
  /// Mermaid text.
  TextStyle get code => bodyMedium!.copyWith(
    fontFamily: AppStyles.codeFamily,
    fontSize: 13,
    height: 1.5,
  );

  /// Names, figures and links that stand out from body text.
  TextStyle get bodyStrong => bodyLarge!.copyWith(fontWeight: FontWeight.w600);

  /// One option in a row of choices.
  TextStyle get choice => labelLarge!.copyWith(fontWeight: FontWeight.w600);

  /// A quiet remark after a field's label.
  TextStyle get labelNote => const TextStyle(fontWeight: FontWeight.w400);

  /// The goal's card when the tree grows sideways.
  TextStyle get treeRootAcross => titleLarge!.copyWith(fontSize: 16);

  /// The line under the goal's title in the tree.
  TextStyle get cardNote => labelMedium!.copyWith(height: 1.2);

  /// The quiet warning under a card's title.
  TextStyle get cardWarning => labelMedium!.copyWith(fontSize: 13, height: 1.2);
}
