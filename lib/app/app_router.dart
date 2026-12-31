import 'package:go_router/go_router.dart';

import '../core/routing/app_routes.dart';
import '../features/goals/presentation/screens/goal_form_screen.dart';
import '../features/goals/presentation/screens/goals_screen.dart';
import '../features/goals/presentation/screens/node_detail_screen.dart';
import '../features/reminders/presentation/screens/reminders_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/tree/presentation/screens/tree_screen.dart';
import 'app_shell.dart';

GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.goals,
  routes: [
    GoRoute(
      path: AppRoutes.newGoalPath,
      builder: (context, state) => GoalFormScreen(
        initialTitle: state.uri.queryParameters['title'] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.nodePath,
      builder: (context, state) =>
          NodeDetailScreen(nodeId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.editNodePath,
      builder: (context, state) =>
          GoalFormScreen(editId: state.pathParameters['id']),
    ),
    GoRoute(
      path: AppRoutes.addStepPath,
      builder: (context, state) =>
          GoalFormScreen(parentId: state.pathParameters['id']),
    ),
    GoRoute(
      path: AppRoutes.treePath,
      builder: (context, state) => TreeScreen(
        goalId: state.pathParameters['id']!,
        selectId: state.uri.queryParameters['select'],
      ),
    ),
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
