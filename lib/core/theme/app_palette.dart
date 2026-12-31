import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/color_math.dart';

enum PaletteMode { light, dark, black }

/// The colours of one theme, derived from a single accent colour. Read it with
/// `Theme.of(context).extension<AppPalette>()!`.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.sheet,
    required this.border,
    required this.line,
    required this.ink,
    required this.muted,
    required this.err,
    required this.onErr,
    required this.ok,
    required this.info,
    required this.fill,
    required this.onFill,
    required this.press,
    required this.link,
    required this.rim,
    required this.dot,
    required this.navy,
    required this.scrim,
    required this.root,
    required this.onRoot,
    required this.rootNote,
    required this.rootLine,
    required this.warn,
    required this.warnEdge,
    required this.toast,
  });

  /// Port of `shades()` in the design, so both give the same colours.
  factory AppPalette.fromSeed(int seed, PaletteMode mode) {
    final dark = mode != PaletteMode.light;
    final isBrand = seed == AppColors.brand;
    final pick = toOklch(seed);

    int tint(int rgb) {
      if (isBrand) return rgb;
      final n = toOklch(rgb);
      final strength = math.min(1.0, pick.c / 0.12);
      return fromOklch((l: n.l, c: n.c * 0.6 * strength, h: pick.h));
    }

    final lightBg = tint(AppColors.cream);
    final lightSheet = tint(AppColors.lightSheet);
    final lightBorder = tint(AppColors.lightBorder);
    const lightSurface = AppColors.white;
    const darkBg = AppColors.navy;
    const darkSurface = AppColors.darkSurface;
    const darkSheet = AppColors.darkSheet;

    final bg = switch (mode) {
      PaletteMode.light => lightBg,
      PaletteMode.dark => darkBg,
      PaletteMode.black => AppColors.black,
    };
    final surface = switch (mode) {
      PaletteMode.light => lightSurface,
      PaletteMode.dark => darkSurface,
      PaletteMode.black => AppColors.blackSurface,
    };
    final sheet = switch (mode) {
      PaletteMode.light => lightSheet,
      PaletteMode.dark => darkSheet,
      PaletteMode.black => AppColors.darkSurface,
    };
    final border = dark ? AppColors.darkBorder : lightBorder;
    final line = switch (mode) {
      PaletteMode.light => tint(AppColors.lightLine),
      PaletteMode.dark => AppColors.darkLine,
      PaletteMode.black => AppColors.darkSheet,
    };
    final ink = dark ? AppColors.cream : AppColors.navy;
    // Black is judged against the dark grounds, so buttons match Dark exactly.
    final grounds = dark
        ? [darkBg, darkSurface, darkSheet]
        : [lightBg, lightSurface, lightSheet];

    // Labels are navy or white, whichever reads better. A few mid-tones need a
    // nudge to reach 4.5.
    final onFill =
        contrastRatio(seed, AppColors.navy) >=
            contrastRatio(seed, AppColors.white)
        ? AppColors.navy
        : AppColors.white;
    final fill = readable(
      seed,
      [onFill],
      4.5,
      onFill == AppColors.navy ? 0.005 : -0.005,
    );

    int pressed(int rgb) {
      final p = toOklch(rgb);
      final down = fromOklch((l: math.max(0, p.l - 0.08), c: p.c, h: p.h));
      if (contrastRatio(down, onFill) >= 4.5) return down;
      return fromOklch((l: math.min(1, p.l + 0.08), c: p.c, h: p.h));
    }

    final linkOnLight = isBrand
        ? AppColors.brandLinkOnLight
        : readable(seed, [lightBg, lightSurface, lightSheet], 4.5, -0.01);
    final glow = isBrand
        ? seed
        : readable(seed, [darkBg, darkSurface, darkSheet], 4.5, 0.01);
    final outlined = grounds.any((g) => contrastRatio(fill, g) < 3);

    Color c(int rgb) => Color(0xFF000000 | rgb);
    return AppPalette(
      bg: c(bg),
      surface: c(surface),
      sheet: c(sheet),
      border: c(border),
      line: c(line),
      ink: c(ink),
      muted: c(dark ? AppColors.darkMuted : AppColors.lightMuted),
      err: c(dark ? AppColors.darkError : AppColors.lightError),
      onErr: c(dark ? AppColors.navy : AppColors.white),
      ok: c(dark ? AppColors.darkOk : AppColors.lightOk),
      info: c(dark ? AppColors.darkInfo : AppColors.lightInfo),
      fill: c(fill),
      onFill: c(onFill),
      press: c(isBrand ? AppColors.brandPress : pressed(fill)),
      link: c(dark ? glow : linkOnLight),
      // Soft outline for marks the page would swallow: tree lines and ticks.
      rim: c(outlined ? border : fill),
      dot: c(dark ? ink : linkOnLight),
      navy: c(AppColors.navy),
      scrim: Color(switch (mode) {
        PaletteMode.light => AppColors.scrimOnLight,
        PaletteMode.dark => AppColors.scrimOnDark,
        PaletteMode.black => AppColors.scrimOnBlack,
      }),
      root: c(dark ? surface : fill),
      onRoot: c(dark ? AppColors.cream : onFill),
      rootNote: c(dark ? glow : onFill),
      rootLine: c(dark ? glow : (outlined ? lightBorder : fill)),
      warn: c(AppColors.warn),
      warnEdge: c(dark ? AppColors.warn : AppColors.warnEdgeOnLight),
      toast: c(dark ? sheet : lightSurface),
    );
  }

  final Color bg, surface, sheet, border, line, ink, muted;
  final Color err, onErr, ok, info;
  final Color fill, onFill, press, link, rim, dot, navy, scrim;
  final Color root, onRoot, rootNote, rootLine;
  final Color warn, warnEdge, toast;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      sheet: mix(sheet, other.sheet),
      border: mix(border, other.border),
      line: mix(line, other.line),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      err: mix(err, other.err),
      onErr: mix(onErr, other.onErr),
      ok: mix(ok, other.ok),
      info: mix(info, other.info),
      fill: mix(fill, other.fill),
      onFill: mix(onFill, other.onFill),
      press: mix(press, other.press),
      link: mix(link, other.link),
      rim: mix(rim, other.rim),
      dot: mix(dot, other.dot),
      navy: mix(navy, other.navy),
      scrim: mix(scrim, other.scrim),
      root: mix(root, other.root),
      onRoot: mix(onRoot, other.onRoot),
      rootNote: mix(rootNote, other.rootNote),
      rootLine: mix(rootLine, other.rootLine),
      warn: mix(warn, other.warn),
      warnEdge: mix(warnEdge, other.warnEdge),
      toast: mix(toast, other.toast),
    );
  }
}
