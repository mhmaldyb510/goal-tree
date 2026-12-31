import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/auth/data/models/auth_failure.dart';
import 'package:goal_tree/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

Finder get _email => find.byType(TextField).first;
Finder get _password => find.byType(TextField).last;

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await settleAccounts(tester);
}

void main() {
  testWidgets('a signed-out person cannot reach the app', (tester) async {
    await pumpApp(tester, auth: AuthMockDataSource());

    expect(find.byType(SignInScreen), findsOneWidget);

    for (final place in [
      AppRoutes.goals,
      AppRoutes.settings,
      AppRoutes.account,
      AppRoutes.node('anything'),
    ]) {
      GoRouter.of(tester.element(find.byType(SignInScreen))).go(place);
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget, reason: place);
      expect(find.byType(GoalsHeader), findsNothing, reason: place);
    }
  });

  testWidgets('a new account opens the goals', (tester) async {
    await pumpApp(tester, auth: AuthMockDataSource());

    await _tap(tester, 'New here? Create an account');
    await tester.enterText(_email, 'sam@example.com');
    await tester.enterText(_password, '123');
    await _tap(tester, 'Create account');
    expect(find.text('Use at least 6 characters.'), findsOneWidget);

    await tester.enterText(_password, 'longenough');
    await _tap(tester, 'Create account');
    expect(find.byType(GoalsHeader), findsOneWidget);
  });

  testWidgets('says why signing in did not work', (tester) async {
    final auth = AuthMockDataSource();
    await pumpApp(tester, auth: auth);

    await _tap(tester, 'Sign in');
    expect(find.text('Type your email first.'), findsOneWidget);
    expect(find.text('Type your password.'), findsOneWidget);

    await tester.enterText(_email, 'not an address');
    await tester.enterText(_password, 'wrong');
    await _tap(tester, 'Sign in');
    expect(find.text('That email address doesn’t look right.'), findsOneWidget);

    await tester.enterText(_email, 'sam@example.com');
    await _tap(tester, 'Sign in');
    expect(find.text('Wrong email or password.'), findsOneWidget);

    auth.failure = AuthFailure.offline;
    await _tap(tester, 'Sign in');
    expect(find.textContaining('No connection'), findsOneWidget);
  });

  testWidgets('a forgotten password is reset by email', (tester) async {
    final auth = AuthMockDataSource();
    await pumpApp(tester, auth: auth);

    await _tap(tester, 'Forgot password?');
    expect(find.text('Type your email first.'), findsOneWidget);
    expect(auth.resets, isEmpty);

    await tester.enterText(_email, ' sam@example.com ');
    await _tap(tester, 'Forgot password?');
    expect(auth.resets, ['sam@example.com']);
    expect(find.textContaining('sam@example.com'), findsWidgets);
  });

  testWidgets('the language can be picked before signing in', (tester) async {
    await pumpApp(tester, auth: AuthMockDataSource());

    await _tap(tester, 'English');
    await loadAndSettle(tester, () async {
      await tester.tap(find.text('Français'));
    });

    expect(find.text('Langue'), findsOneWidget);
  });
}
