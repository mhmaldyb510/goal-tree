import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

/// Actions pinned under a screen. It rises with the keyboard.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child, this.aboveTabBar = false});

  final Widget child;

  /// The tab bar below already keeps clear of the system gestures.
  final bool aboveTabBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: palette.line)),
        ),
        child: SafeArea(
          top: false,
          bottom: !aboveTabBar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: child,
          ),
        ),
      ),
    );
  }
}
