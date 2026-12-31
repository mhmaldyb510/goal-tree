/// Every fixed colour in the app, as 24-bit sRGB integers so the palette maths
/// can work on them. Screens read colours from `AppPalette`, not from here.
abstract final class AppColors {
  static const navy = 0x070A12;
  static const cream = 0xFEF9E4;
  static const white = 0xFFFFFF;
  static const black = 0x000000;
  static const transparent = 0x00000000;

  // Accent colours the person can choose from. Yellow is the brand default.
  static const brand = 0xFDCF00;
  static const coral = 0xFF7A59;
  static const pink = 0xF25C9A;
  static const violet = 0x7C5CFC;
  static const blue = 0x2563EB;
  static const green = 0x2FB573;
  static const swatches = [brand, coral, pink, violet, blue, green];

  // Hand-picked companions of the brand yellow.
  static const brandLinkOnLight = 0x8A5A00;
  static const brandPress = 0xFCA400;

  static const warn = 0xFCA400;
  static const warnEdgeOnLight = 0x8A5A00;

  // Light theme. Paper tones are tinted towards the accent colour.
  static const lightSheet = 0xF5EDCF;
  static const lightBorder = 0x857C5C;
  static const lightLine = 0xE8DFC0;
  static const lightMuted = 0x4A5268;
  static const lightError = 0xB3261E;
  static const lightOk = 0x176B3A;
  static const lightInfo = 0x1F5FC4;

  // Dark theme.
  static const darkSurface = 0x141A2B;
  static const darkSheet = 0x1D2540;
  static const darkBorder = 0x66708C;
  static const darkLine = 0x2A3350;
  static const darkMuted = 0x9AA3B5;
  static const darkError = 0xFF8A80;
  static const darkOk = 0x4FD383;
  static const darkInfo = 0x7FB0FF;

  // Black theme only replaces the four grounds of the dark theme.
  static const blackSurface = 0x0B0F1A;

  // Behind dialogs, as ARGB because these are translucent.
  static const scrimOnLight = 0x73070A12;
  static const scrimOnDark = 0x99000000;
  static const scrimOnBlack = 0xB3000000;
}
