import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/auth_data_source.dart';
import '../../data/models/auth_failure.dart';
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._auth) : super(const SignInIdle());

  final AuthDataSource _auth;

  Future<void> submit(String email, String password, {required bool joining}) =>
      _run(
        () => joining
            ? _auth.createAccount(email, password)
            : _auth.signIn(email, password),
      );

  Future<void> google() => _run(_auth.signInWithGoogle);

  Future<void> resetPassword(String email) =>
      _run(() => _auth.sendPasswordReset(email), after: SignInResetSent(email));

  /// Forgets the last message once the person starts typing again.
  void clear() {
    if (state is! SignInBusy) emit(const SignInIdle());
  }

  Future<void> _run(
    Future<void> Function() action, {
    SignInState after = const SignInIdle(),
  }) async {
    if (state is SignInBusy) return;
    emit(const SignInBusy());
    var next = after;
    try {
      await action();
    } on AuthException catch (error) {
      next = error.failure == AuthFailure.cancelled
          ? const SignInIdle()
          : SignInFailed(error.failure);
    }
    // Signing in replaces the screen, which closes this.
    if (!isClosed) emit(next);
  }
}
