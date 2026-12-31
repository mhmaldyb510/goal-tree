sealed class AccountState {
  const AccountState({required this.syncOn, this.unsent});

  final bool syncOn;

  /// Whether changes are waiting to reach the server. Null until checked.
  final bool? unsent;
}

final class AccountReady extends AccountState {
  const AccountReady({required super.syncOn, super.unsent});
}

/// Waiting for the server.
final class AccountBusy extends AccountState {
  const AccountBusy({required super.syncOn, super.unsent});
}
