enum ThemeChoice { light, dark, black, auto }

class Appearance {
  const Appearance({
    this.theme = ThemeChoice.light,
    this.lastDark = ThemeChoice.dark,
  });

  final ThemeChoice theme;

  /// The dark theme that Auto and the sun or moon button come back to.
  final ThemeChoice lastDark;
}
