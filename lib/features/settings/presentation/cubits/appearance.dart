import '../../../../core/tree_layout/tree_layout.dart';
import '../../../../core/utils/app_colors.dart';

enum ThemeChoice { light, dark, black, auto }

class Appearance {
  const Appearance({
    this.theme = ThemeChoice.light,
    this.lastDark = ThemeChoice.dark,
    this.color = AppColors.brand,
    this.treeDirection = TreeDirection.down,
  });

  final ThemeChoice theme;

  /// The dark theme that Auto and the sun or moon button come back to.
  final ThemeChoice lastDark;

  /// The accent color every palette is made from.
  final int color;

  final TreeDirection treeDirection;

  Appearance copyWith({
    ThemeChoice? theme,
    ThemeChoice? lastDark,
    int? color,
    TreeDirection? treeDirection,
  }) => Appearance(
    theme: theme ?? this.theme,
    lastDark: lastDark ?? this.lastDark,
    color: color ?? this.color,
    treeDirection: treeDirection ?? this.treeDirection,
  );
}
