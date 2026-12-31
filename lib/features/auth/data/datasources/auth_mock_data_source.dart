import 'dart:async';

import '../models/app_user.dart';
import '../models/auth_failure.dart';
import 'auth_data_source.dart';

/// Accounts kept in memory. Starts signed out unless given a [user].
class AuthMockDataSource implements AuthDataSource {
  AuthMockDataSource({AppUser? user, this.password = 'secret123'})
    : _user = user {
    if (user != null) _passwords[user.email] = password;
  }

  /// Signed in, for screens behind the sign-in.
  AuthMockDataSource.signedIn()
    : this(
        user: const AppUser(
          id: 'lina',
          name: 'Lina Haddad',
          email: 'lina@example.com',
          hasPassword: true,
        ),
      );

  final String password;

  /// While set, every change fails with it.
  AuthFailure? failure;

  /// Where reset links were sent.
  final resets = <String>[];

  AppUser? _user;
  final _passwords = <String, String>{};
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> watchUser() => Stream.multi((listener) {
    listener.add(_user);
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    if (_passwords[email] != password) {
      throw const AuthException(AuthFailure.wrongCredentials);
    }
    _become(AppUser(id: email, email: email, hasPassword: true));
  }

  @override
  Future<void> createAccount(String email, String password) async {
    _check();
    if (_passwords.containsKey(email)) {
      throw const AuthException(AuthFailure.emailInUse);
    }
    _passwords[email] = password;
    _become(AppUser(id: email, email: email, hasPassword: true));
  }

  @override
  Future<void> signInWithGoogle() async {
    _check();
    _become(
      const AppUser(id: 'google', email: 'g@example.com', hasGoogle: true),
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _check();
    resets.add(email);
  }

  @override
  Future<void> updateName(String name) async => _change(name: name);

  @override
  Future<void> updateEmail(String email) async => _check();

  @override
  Future<void> linkGoogle() async => _change(hasGoogle: true);

  @override
  Future<void> unlinkGoogle() async {
    if (!(_user?.hasPassword ?? false)) {
      throw const AuthException(AuthFailure.lastProvider);
    }
    _change(hasGoogle: false);
  }

  @override
  Future<void> confirmIdentity({String? password}) async {
    _check();
    if (password != null && _passwords[_user?.email] != password) {
      throw const AuthException(AuthFailure.wrongCredentials);
    }
  }

  @override
  Future<void> deleteAccount() async {
    _check();
    _passwords.remove(_user?.email);
    _become(null);
  }

  @override
  Future<void> signOut() async => _become(null);

  void _change({String? name, bool? hasGoogle}) {
    _check();
    final user = _user!;
    _become(
      AppUser(
        id: user.id,
        name: name ?? user.name,
        email: user.email,
        hasPassword: user.hasPassword,
        hasGoogle: hasGoogle ?? user.hasGoogle,
      ),
    );
  }

  void _check() {
    if (failure case final reason?) throw AuthException(reason);
  }

  void _become(AppUser? user) {
    _user = user;
    _changes.add(user);
  }
}
