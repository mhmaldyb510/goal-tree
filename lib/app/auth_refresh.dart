import 'dart:async';

import 'package:flutter/foundation.dart';

import '../features/auth/data/datasources/auth_data_source.dart';

/// Tells the router when someone signs in or out.
class AuthRefresh extends ChangeNotifier {
  AuthRefresh(AuthDataSource auth, {required VoidCallback onUserChanged}) {
    var id = auth.currentUser?.id;
    _watching = auth.watchUser().listen((user) {
      if (user?.id == id) return;
      id = user?.id;
      onUserChanged();
      notifyListeners();
    });
  }

  late final StreamSubscription<Object?> _watching;

  @override
  void dispose() {
    _watching.cancel();
    super.dispose();
  }
}
