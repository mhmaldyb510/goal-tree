import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/auth/data/models/app_user.dart';
import 'package:goal_tree/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await settleAccounts(tester);
}

Future<void> _openAccount(WidgetTester tester) =>
    openPlace(tester, AppRoutes.account);

void main() {
  testWidgets('deleting takes the password, then removes goals and account', (
    tester,
  ) async {
    final auth = AuthMockDataSource.signedIn();
    final nodes = sampleSource();
    await pumpApp(tester, auth: auth, nodes: nodes);
    await _openAccount(tester);

    await _tap(tester, 'Delete account');
    await _tap(tester, 'Delete it');
    await tester.enterText(find.byType(TextField).last, 'not it');
    await _tap(tester, 'Confirm');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(await nodes.getNodes(), isNotEmpty);
    expect(auth.currentUser, isNotNull);

    await _tap(tester, 'Delete account');
    await _tap(tester, 'Delete it');
    await tester.enterText(find.byType(TextField).last, 'secret123');
    await _tap(tester, 'Confirm');

    expect(await nodes.getNodes(), isEmpty);
    expect(auth.currentUser, isNull);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('keeping the account changes nothing', (tester) async {
    final auth = AuthMockDataSource.signedIn();
    await pumpApp(tester, auth: auth);
    await _openAccount(tester);

    await _tap(tester, 'Delete account');
    await _tap(tester, 'Keep account');

    expect(auth.currentUser, isNotNull);
  });

  testWidgets('signing out warns when changes are only on the phone', (
    tester,
  ) async {
    final auth = AuthMockDataSource.signedIn();
    await pumpApp(tester, auth: auth, sync: SyncMockDataSource(unsent: true));
    await _openAccount(tester);

    await _tap(tester, 'Sign out');
    expect(find.text('Sign out anyway'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect(auth.currentUser, isNotNull);

    await _tap(tester, 'Sign out');
    await _tap(tester, 'Sign out anyway');
    expect(auth.currentUser, isNull);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('the sync switch says what it means', (tester) async {
    final sync = SyncMockDataSource();
    await pumpApp(tester, sync: sync);
    await _openAccount(tester);
    expect(find.text('Synced just now'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(sync.isOn, isFalse);
    expect(find.text('Sync is off, saved on this phone only'), findsOneWidget);
  });

  testWidgets('a new name is kept when leaving the screen', (tester) async {
    final auth = AuthMockDataSource.signedIn();
    await pumpApp(tester, auth: auth);
    await _openAccount(tester);

    await tester.enterText(find.byType(TextField).first, 'Lina H.');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(auth.currentUser?.name, 'Lina H.');
  });

  testWidgets('the only way to sign in cannot be removed', (tester) async {
    final auth = AuthMockDataSource(
      user: const AppUser(id: 'g', email: 'g@example.com', hasGoogle: true),
    );
    await pumpApp(tester, auth: auth);
    await _openAccount(tester);

    await _tap(tester, 'Disconnect');

    expect(find.text('You need at least one way to sign in.'), findsOneWidget);
    expect(auth.currentUser?.hasGoogle, isTrue);
  });

  testWidgets('the next person does not see the last one’s goals', (
    tester,
  ) async {
    final auth = AuthMockDataSource.signedIn();
    final stores = {'lina': sampleSource()};
    await pumpApp(
      tester,
      auth: auth,
      nodesFor: (id) => stores.putIfAbsent(id, NodeMockDataSource.new),
    );
    expect(find.text('Run a marathon'), findsWidgets);

    await auth.signOut();
    await settleAccounts(tester);
    expect(find.byType(SignInScreen), findsOneWidget);
    await auth.createAccount('sam@example.com', 'longenough');
    await settleAccounts(tester);

    expect(find.text('Run a marathon'), findsNothing);
    expect(stores.keys, ['lina', 'sam@example.com']);
  });

  testWidgets('a new email needs the password, then its link', (tester) async {
    final auth = AuthMockDataSource.signedIn();
    await pumpApp(tester, auth: auth);
    await _openAccount(tester);
    final email = find.byType(TextField).at(1);
    String shown() => tester.widget<TextField>(email).controller!.text;

    Future<void> type(String address) async {
      await tester.enterText(email, address);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleAccounts(tester);
    }

    await type('not an address');
    expect(find.text('That email address doesn’t look right.'), findsOneWidget);

    await type('new@example.com');
    await tester.enterText(find.byType(TextField).last, 'not it');
    await _tap(tester, 'Confirm');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(shown(), 'lina@example.com');

    await type('new@example.com');
    await tester.enterText(find.byType(TextField).last, 'secret123');
    await _tap(tester, 'Confirm');
    expect(find.textContaining('new@example.com to confirm'), findsOneWidget);
    // Unchanged until the link is opened.
    expect(shown(), 'lina@example.com');
  });
}
