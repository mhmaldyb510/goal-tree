/// Whether changes are being exchanged with the server.
abstract interface class SyncDataSource {
  bool get isOn;

  Future<void> setOn(bool on);

  /// Whether some changes are still only on this phone.
  Future<bool> hasUnsent();
}
