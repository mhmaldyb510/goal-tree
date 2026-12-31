import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:goal_tree/features/auth/presentation/cubits/account_cubit.dart';
import 'package:goal_tree/features/auth/presentation/cubits/account_state.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/goals/data/datasources/sync_mock_data_source.dart';

class _SlowSync extends SyncMockDataSource {
  final answer = Completer<bool>();

  @override
  Future<bool> hasUnsent() => answer.future;
}

class _SlowAuth extends AuthMockDataSource {
  _SlowAuth() : super.signedIn();

  final answer = Completer<void>();

  @override
  Future<void> updateName(String name) => answer.future;
}

void main() {
  test('the sync check does not end a change that is still running', () async {
    final sync = _SlowSync();
    final auth = _SlowAuth();
    final cubit = AccountCubit(auth, sync, NodeMockDataSource());

    final renaming = cubit.rename('Lina');
    sync.answer.complete(false);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, isA<AccountBusy>());
    expect(cubit.state.unsent, isFalse);

    auth.answer.complete();
    await renaming;
    expect(cubit.state, isA<AccountReady>());
    await cubit.close();
  });
}
