import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/routing/app_routes.dart';
import '../features/auth/data/datasources/auth_data_source.dart';
import '../features/auth/presentation/screens/account_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/goals/presentation/screens/goal_form_screen.dart';
import '../features/goals/presentation/screens/goals_screen.dart';
import '../features/goals/presentation/screens/node_detail_screen.dart';
import '../features/mermaid/presentation/screens/export_screen.dart';
import '../features/mermaid/presentation/screens/import_screen.dart';
import '../features/reminders/presentation/screens/reminders_screen.dart';
import '../features/settings/presentation/screens/language_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/tree/presentation/screens/tree_screen.dart';
import '../features/goals/data/datasources/node_data_source.dart';
import 'app_shell.dart';
import 'signed_in_scope.dart';

/// Signed-out people reach only the sign-in and language screens.
GoRouter createAppRouter({
  required AuthDataSource auth,
  required Listenable refresh,
  required NodeDataSource Function(String userId) nodesFor,
}) => GoRouter(
  initialLocation: AppRoutes.goals,
  refreshListenable: refresh,
  redirect: (context, state) {
    final at = state.matchedLocation;
    if (at == AppRoutes.language) return null;
    if (auth.currentUser == null) {
      return at == AppRoutes.signIn ? null : AppRoutes.signIn;
    }
    return at == AppRoutes.signIn ? AppRoutes.goals : null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.signIn,
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: AppRoutes.language,
      builder: (context, state) => const LanguageScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        final user = auth.currentUser;
        // Gone while the redirect to sign-in is on its way.
        if (user == null) return const SizedBox.shrink();
        return SignedInScope(
          key: ValueKey(user.id),
          createNodes: () => nodesFor(user.id),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.account,
          builder: (context, state) => const AccountScreen(),
        ),
        GoRoute(
          path: AppRoutes.import,
          builder: (context, state) => const ImportScreen(),
        ),
        GoRoute(
          path: AppRoutes.exportPath,
          builder: (context, state) =>
              ExportScreen(goalId: state.uri.queryParameters['goal']),
        ),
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
    ),
  ],
);
