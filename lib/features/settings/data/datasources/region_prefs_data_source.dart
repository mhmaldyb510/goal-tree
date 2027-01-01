import 'package:shared_preferences/shared_preferences.dart';

import 'region_data_source.dart';

class RegionPrefsDataSource implements RegionDataSource {
  const RegionPrefsDataSource(this._preferences);

  static const _clock = 'region.clock';
  static const _dateOrder = 'region.dateOrder';
  static const _digits = 'region.digits';

  final SharedPreferences _preferences;

  @override
  String? readClock() => _preferences.getString(_clock);

  @override
  String? readDateOrder() => _preferences.getString(_dateOrder);

  @override
  String? readDigits() => _preferences.getString(_digits);

  @override
  Future<void> saveClock(String clock) => _preferences.setString(_clock, clock);

  @override
  Future<void> saveDateOrder(String order) =>
      _preferences.setString(_dateOrder, order);

  @override
  Future<void> saveDigits(String digits) =>
      _preferences.setString(_digits, digits);
}
