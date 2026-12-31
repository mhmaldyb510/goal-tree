import 'sync_data_source.dart';

class SyncMockDataSource implements SyncDataSource {
  SyncMockDataSource({this.unsent = false});

  /// What [hasUnsent] answers.
  bool unsent;

  @override
  var isOn = true;

  @override
  Future<void> setOn(bool on) async => isOn = on;

  @override
  Future<bool> hasUnsent() async => unsent;
}
