import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_tab_bar.dart';
import '../features/goals/presentation/widgets/goals/quick_add_bar.dart';

/// The frame around the three tabs.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: SafeArea(bottom: false, child: shell),
      // Kept here rather than on the screen, so messages appear above it.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shell.currentIndex == 0) const QuickAddBar(),
          if (!isTyping)
            AppTabBar(
              currentIndex: shell.currentIndex,
              onSelect: (index) => shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              ),
            ),
        ],
      ),
    );
  }
}
