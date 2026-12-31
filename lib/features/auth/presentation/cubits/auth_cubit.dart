import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/auth_data_source.dart';
import '../../data/models/app_user.dart';
import 'auth_state.dart';

/// Who is signed in.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(AuthDataSource auth) : super(_of(auth.currentUser)) {
    _watching = auth.watchUser().listen((user) => emit(_of(user)));
  }

  late final StreamSubscription<AppUser?> _watching;

  static AuthState _of(AppUser? user) =>
      user == null ? const AuthSignedOut() : AuthSignedIn(user);

  @override
  Future<void> close() {
    _watching.cancel();
    return super.close();
  }
}
