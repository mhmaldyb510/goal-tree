import '../models/app_user.dart';

/// Accounts. Every method that can be refused throws an `AuthException`.
abstract interface class AuthDataSource {
  AppUser? get currentUser;

  /// The person now, then after each sign-in, sign-out or account change.
  Stream<AppUser?> watchUser();

  Future<void> signIn(String email, String password);

  Future<void> createAccount(String email, String password);

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> updateName(String name);

  /// Sends a link to the new address. The email changes once it is opened.
  Future<void> updateEmail(String email);

  Future<void> linkGoogle();

  Future<void> unlinkGoogle();

  /// Proves it is still the same person: with the password, or with Google.
  Future<void> confirmIdentity({String? password});

  Future<void> deleteAccount();

  Future<void> signOut();
}
