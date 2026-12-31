/// Why signing in or changing the account did not work.
enum AuthFailure {
  invalidEmail,
  wrongCredentials,
  emailInUse,
  weakPassword,
  tooManyAttempts,
  offline,
  needsRecentSignIn,

  /// The person closed the Google sheet, which needs no message.
  cancelled,

  /// The Google account already belongs to another GoalTree account.
  alreadyLinked,

  /// Removing it would leave no way to sign in.
  lastProvider,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}
