import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_user.dart';
import '../models/auth_failure.dart';
import 'auth_data_source.dart';

class AuthFirebaseDataSource implements AuthDataSource {
  AuthFirebaseDataSource(this._auth);

  final FirebaseAuth _auth;
  Future<void>? _googleReady;

  @override
  AppUser? get currentUser => _read(_auth.currentUser);

  @override
  Stream<AppUser?> watchUser() => _auth.userChanges().map(_read);

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> createAccount(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> signInWithGoogle() =>
      _guard(() async => _auth.signInWithCredential(await _google()));

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> updateName(String name) =>
      _guard(() => _user.updateDisplayName(name));

  @override
  Future<void> updateEmail(String email) =>
      _guard(() => _user.verifyBeforeUpdateEmail(email));

  @override
  Future<void> linkGoogle() =>
      _guard(() async => _user.linkWithCredential(await _google()));

  @override
  Future<void> unlinkGoogle() async {
    if (_user.providerData.length < 2) {
      throw const AuthException(AuthFailure.lastProvider);
    }
    await _guard(() => _user.unlink(GoogleAuthProvider.PROVIDER_ID));
  }

  @override
  Future<void> confirmIdentity({String? password}) => _guard(() async {
    final credential = password == null
        ? await _google()
        : EmailAuthProvider.credential(email: _user.email!, password: password);
    await _user.reauthenticateWithCredential(credential);
  });

  @override
  Future<void> deleteAccount() => _guard(() => _user.delete());

  @override
  Future<void> signOut() async {
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  User get _user => _auth.currentUser!;

  /// Asks the person to pick a Google account.
  Future<OAuthCredential> _google() async {
    await (_googleReady ??= GoogleSignIn.instance.initialize());
    final account = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  AppUser? _read(User? user) {
    if (user == null) return null;
    bool has(String provider) =>
        user.providerData.any((info) => info.providerId == provider);
    return AppUser(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      hasPassword: has(EmailAuthProvider.PROVIDER_ID),
      hasGoogle: has(GoogleAuthProvider.PROVIDER_ID),
    );
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_failureOf(error.code));
    } on GoogleSignInException catch (error) {
      throw AuthException(
        error.code == GoogleSignInExceptionCode.canceled
            ? AuthFailure.cancelled
            : AuthFailure.unknown,
      );
    } catch (error, stack) {
      // Anything else still has to end the waiting.
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      throw const AuthException(AuthFailure.unknown);
    }
  }

  static AuthFailure _failureOf(String code) => switch (code) {
    'invalid-email' => AuthFailure.invalidEmail,
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'user-mismatch' => AuthFailure.wrongCredentials,
    'email-already-in-use' ||
    'account-exists-with-different-credential' => AuthFailure.emailInUse,
    'weak-password' => AuthFailure.weakPassword,
    'too-many-requests' => AuthFailure.tooManyAttempts,
    'network-request-failed' => AuthFailure.offline,
    'requires-recent-login' => AuthFailure.needsRecentSignIn,
    'credential-already-in-use' ||
    'provider-already-linked' => AuthFailure.alreadyLinked,
    _ => AuthFailure.unknown,
  };
}
