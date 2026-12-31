import '../../data/models/auth_failure.dart';

sealed class SignInState {
  const SignInState();
}

final class SignInIdle extends SignInState {
  const SignInIdle();
}

final class SignInBusy extends SignInState {
  const SignInBusy();
}

final class SignInFailed extends SignInState {
  const SignInFailed(this.failure);

  final AuthFailure failure;
}

final class SignInResetSent extends SignInState {
  const SignInResetSent(this.email);

  final String email;
}
