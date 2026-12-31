import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../goals/data/datasources/node_data_source.dart';
import '../../../goals/data/datasources/sync_data_source.dart';
import '../../data/datasources/auth_data_source.dart';
import '../../data/models/auth_failure.dart';
import 'account_state.dart';

/// Changes to the account. Each returns why it failed, or null.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._auth, this._sync, this._nodes)
    : super(AccountReady(syncOn: _sync.isOn)) {
    checkSync();
  }

  final AuthDataSource _auth;
  final SyncDataSource _sync;
  final NodeDataSource _nodes;

  Future<AuthFailure?> rename(String name) =>
      _run(() => _auth.updateName(name));

  Future<AuthFailure?> changeEmail(String email, {String? password}) =>
      _run(() async {
        await _auth.confirmIdentity(password: password);
        await _auth.updateEmail(email);
      });

  Future<AuthFailure?> sendReset(String email) =>
      _run(() => _auth.sendPasswordReset(email));

  Future<AuthFailure?> setGoogle({required bool connected}) =>
      _run(connected ? _auth.linkGoogle : _auth.unlinkGoogle);

  Future<void> setSync({required bool on}) async {
    await _sync.setOn(on);
    if (isClosed) return;
    emit(AccountReady(syncOn: on));
    await checkSync();
  }

  /// Finds out whether everything has reached the server.
  Future<void> checkSync() async {
    final unsent = await _sync.hasUnsent();
    if (isClosed) return;
    // A change may have started meanwhile, and it is still running.
    emit(
      state is AccountBusy
          ? AccountBusy(syncOn: _sync.isOn, unsent: unsent)
          : AccountReady(syncOn: _sync.isOn, unsent: unsent),
    );
  }

  Future<bool> hasUnsentChanges() async {
    emit(AccountBusy(syncOn: state.syncOn, unsent: state.unsent));
    final unsent = await _sync.hasUnsent();
    if (!isClosed) {
      emit(AccountReady(syncOn: state.syncOn, unsent: unsent));
    }
    return unsent;
  }

  /// The next person to sign in starts with syncing on.
  Future<void> signOut() async {
    await _auth.signOut();
    await _sync.setOn(true);
  }

  /// Removes every goal first, while the account can still reach them.
  Future<AuthFailure?> deleteAccount({String? password}) => _run(() async {
    await _auth.confirmIdentity(password: password);
    await _sync.setOn(true);
    await _nodes.deleteEverything();
    await _auth.deleteAccount();
  });

  Future<AuthFailure?> _run(Future<void> Function() action) async {
    emit(AccountBusy(syncOn: state.syncOn, unsent: state.unsent));
    AuthFailure? failure;
    try {
      await action();
    } on AuthException catch (error) {
      failure = error.failure == AuthFailure.cancelled ? null : error.failure;
    } catch (_) {
      failure = AuthFailure.unknown;
    }
    if (!isClosed) {
      emit(AccountReady(syncOn: _sync.isOn, unsent: state.unsent));
    }
    return failure;
  }
}
