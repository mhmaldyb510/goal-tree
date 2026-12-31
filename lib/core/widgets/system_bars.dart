import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../utils/app_colors.dart';

/// Matches the phone's status and navigation bars to the theme.
class SystemBars extends StatelessWidget {
  const SystemBars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final icons = isDark ? Brightness.light : Brightness.dark;
    final base = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The page shows through the status bar, and the navigation bar continues
      // the bottom bar.
      value: base.copyWith(
        statusBarColor: const Color(AppColors.transparent),
        systemNavigationBarColor: theme.extension<AppPalette>()!.surface,
        systemNavigationBarIconBrightness: icons,
      ),
      child: child,
    );
  }
}
