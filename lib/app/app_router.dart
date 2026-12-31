import 'package:go_router/go_router.dart';

import '../core/widgets/app_shell.dart';
import '../features/goals/presentation/screens/goals_screen.dart';
import '../features/reminders/presentation/screens/reminders_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

abstract final class AppRoutes {
  static const goals = '/goals';
  static const reminders = '/reminders';
  static const settings = '/settings';
}

GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.goals,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.goals,
              builder: (context, state) => const GoalsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.reminders,
              builder: (context, state) => const RemindersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
