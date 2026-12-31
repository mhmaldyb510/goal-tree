import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../utils/app_colors.dart';
import 'app_tab_bar.dart';

/// The frame around the three tabs.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final icons = isDark ? Brightness.light : Brightness.dark;
    final base = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The page shows through the status bar, and the navigation bar
      // continues the tab bar.
      value: base.copyWith(
        statusBarColor: const Color(AppColors.transparent),
        systemNavigationBarColor: theme.extension<AppPalette>()!.surface,
        systemNavigationBarIconBrightness: icons,
      ),
      child: Scaffold(
        body: SafeArea(bottom: false, child: shell),
        bottomNavigationBar: AppTabBar(
          currentIndex: shell.currentIndex,
          onSelect: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
        ),
      ),
    );
  }
}
