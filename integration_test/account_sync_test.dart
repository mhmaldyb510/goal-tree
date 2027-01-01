import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/auth/presentation/screens/account_screen.dart';
import 'package:goal_tree/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:goal_tree/features/goals/presentation/screens/goal_form_screen.dart';
import 'package:goal_tree/features/goals/presentation/widgets/goals/goals_header.dart';
import 'package:goal_tree/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/local_firebase.dart';

// Runs against the local emulators, and reads them directly to see what a
// second device would see.
const _project = 'goaltree-40022';
const _store =
    'http://localhost:8080/v1/projects/$_project/databases/(default)/documents';

Future<Map<String, dynamic>> _call(
  String method,
  String url, [
  Object? body,
]) async {
  final client = HttpClient();
  final request = await client.openUrl(method, Uri.parse(url));
  // The emulator's key to everything, past the security rules.
  request.headers.set('Authorization', 'Bearer owner');
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  client.close();
  return text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>;
}

Future<List<String>> _serverTitles(String uid) async {
  final found = await _call('GET', '$_store/users/$uid/nodes');
  return [
    for (final doc in (found['documents'] as List<dynamic>? ?? const []))
      (doc as Map)['fields']['title']['stringValue'] as String,
  ]..sort();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an account and its goals', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await startGoalTree(connect: useLocalFirebase);
    await binding.convertFlutterSurfaceToImage();

    Future<void> until(bool Function() done, String what) async {
      for (var i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (done()) return;
      }
      fail('Timed out waiting for $what');
    }

    bool shows(Object what) => switch (what) {
      final String text => find.textContaining(text).evaluate().isNotEmpty,
      final Type type => find.byType(type).evaluate().isNotEmpty,
      _ => false,
    };

    Future<void> see(Object what) => until(() => shows(what), '$what');

    Future<void> shot(String name) async {
      // Two frames: the picture can be one behind.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      await binding.takeScreenshot(name);
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder.last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder.last);
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> press(String label) => tap(find.text(label));

    /// For a row further down the settings list than is built yet.
    Future<void> pressBelow(String label) async {
      await tester.scrollUntilVisible(
        find.text(label),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await press(label);
    }

    Future<int> reminders() async =>
        (await FlutterLocalNotificationsPlugin().pendingNotificationRequests())
            .length;
    final fields = find.byType(TextField);

    Future<void> addGoal(String title) async {
      await tester.enterText(fields.first, title);
      await press('Add');
      await see(GoalFormScreen);
      await press('Create goal');
      await see(title);
      await tap(find.byTooltip('Back to goals'));
      await see(GoalsHeader);
    }

    // Signed out, with nothing left over from an earlier run.
    await FirebaseAuth.instance.signOut();
    await see(SignInScreen);
    await shot('m4_01_sign_in');

    final email = 'e2e-${DateTime.now().millisecondsSinceEpoch}@example.com';
    const password = 'first-password';
    await press('New here? Create an account');
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, password);
    await press('Create account');
    await see(GoalsHeader);
    await shot('m4_02_no_goals');
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await addGoal('Learn to sail');
    for (var i = 0; i < 50; i++) {
      if ((await _serverTitles(uid)).isNotEmpty) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(await _serverTitles(uid), ['Learn to sail']);
    // A new goal is reminded of, and its quiet alert planned.
    for (var i = 0; i < 50; i++) {
      if (await reminders() >= 2) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(await reminders(), 2);

    // Another device writes, and it arrives here.
    final now = DateTime.now().toUtc().toIso8601String();
    await _call('POST', '$_store/users/$uid/nodes?documentId=other', {
      'fields': {
        'title': {'stringValue': 'From another device'},
        'progress': {'integerValue': '0'},
        'parentId': {'nullValue': null},
        'createdAt': {'timestampValue': now},
        'lastActivityAt': {'timestampValue': now},
      },
    });
    await see('From another device');
    await shot('m4_03_two_goals');

    // Sync off: the change stays on the phone.
    await press('Settings');
    await shot('m4_04_settings');
    await press('Account');
    await see(AccountScreen);
    await see('Synced just now');
    await shot('m4_05_account');
    await tap(find.byType(Switch));
    await see('Sync is off');
    await tap(find.byTooltip('Back'));
    await press('Goals');
    await addGoal('Written offline');
    await tester.pump(const Duration(seconds: 2));
    expect(await _serverTitles(uid), ['From another device', 'Learn to sail']);

    // Signing out now warns.
    await press('Settings');
    await press('Account');
    await see(AccountScreen);
    await press('Sign out');
    await see('Sign out anyway');
    await shot('m4_06_unsent_warning');
    await press('Cancel');

    // Sync on: it reaches the server.
    await tap(find.byType(Switch));
    await see('Synced just now');
    expect(await _serverTitles(uid), [
      'From another device',
      'Learn to sail',
      'Written offline',
    ]);

    // A new name.
    await tester.enterText(fields.first, 'Sam Rivers');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await until(
      () => FirebaseAuth.instance.currentUser?.displayName == 'Sam Rivers',
      'the new name',
    );

    await press('Sign out');
    await see(SignInScreen);

    // Wrong password, then a reset link, then the right one.
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, 'not the password');
    await press('Sign in');
    await see('Wrong email or password');
    await shot('m4_07_wrong_password');
    await press('Forgot password?');
    await see('Reset link sent');
    final codes = await _call(
      'GET',
      'http://localhost:9099/emulator/v1/projects/$_project/oobCodes',
    );
    expect(
      (codes['oobCodes'] as List<dynamic>).where(
        (code) =>
            (code as Map)['email'] == email &&
            code['requestType'] == 'PASSWORD_RESET',
      ),
      isNotEmpty,
    );
    await tester.enterText(fields.last, password);
    await press('Sign in');
    await see('Written offline');

    // Arabic, then back to the phone's language.
    await press('Settings');
    await pressBelow('Language');
    await see('Dates and times');
    await press('العربية');
    await see('هكذا ستظهر التواريخ والأوقات');
    await shot('m4_08_language_arabic');
    // The screens underneath change too, and the goals stay as typed.
    await tap(find.byType(IconButton).first);
    await see('الإعدادات');
    await shot('m4_08b_settings_arabic');
    await press('الأهداف');
    await see('Written offline');
    await shot('m4_08c_goals_arabic');
    await press('الإعدادات');
    await pressBelow('اللغة');
    await press('مثل لغة الهاتف');
    await see('Dates and times');
    await tap(find.byType(IconButton).first);
    await see('Language and region');

    // Deleting removes the goals and the account.
    await tester.scrollUntilVisible(
      find.text('Account'),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await press('Account');
    await see(AccountScreen);
    await press('Delete account');
    await see('Delete your account?');
    await shot('m4_09_delete_ask');
    await press('Delete it');
    await see('Sign in again to continue');
    await tester.enterText(fields.last, password);
    await press('Confirm');
    await see(SignInScreen);
    await shot('m4_10_deleted');

    expect(await _serverTitles(uid), isEmpty);
    expect(await reminders(), 0);
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, password);
    await press('Sign in');
    await see('Wrong email or password');
  });
}
