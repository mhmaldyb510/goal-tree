import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_data_source.dart';

/// Turns Firestore's network on and off, and remembers which.
class SyncFirestoreDataSource implements SyncDataSource {
  SyncFirestoreDataSource(this._firestore, this._preferences);

  static const _key = 'sync.on';
  static const _patience = Duration(seconds: 4);

  final FirebaseFirestore _firestore;
  final SharedPreferences _preferences;

  @override
  bool get isOn => _preferences.getBool(_key) ?? true;

  @override
  Future<void> setOn(bool on) async {
    await _preferences.setBool(_key, on);
    await (on ? _firestore.enableNetwork() : _firestore.disableNetwork());
  }

  /// Puts back the choice made before the app was closed.
  Future<void> restore() async {
    if (!isOn) await _firestore.disableNetwork();
  }

  @override
  Future<bool> hasUnsent() async {
    try {
      await _firestore.waitForPendingWrites().timeout(_patience);
      return false;
    } on TimeoutException {
      return true;
    } on FirebaseException {
      // Signing out cancels the wait.
      return true;
    }
  }
}
