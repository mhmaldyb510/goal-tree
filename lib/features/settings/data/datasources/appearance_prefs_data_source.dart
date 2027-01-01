import 'package:shared_preferences/shared_preferences.dart';

import 'appearance_data_source.dart';

class AppearancePrefsDataSource implements AppearanceDataSource {
  const AppearancePrefsDataSource(this._preferences);

  static const _theme = 'appearance.theme';
  static const _lastDark = 'appearance.lastDarkTheme';
  static const _color = 'appearance.color';
  static const _treeDirection = 'appearance.treeDirection';

  final SharedPreferences _preferences;

  @override
  String? readTheme() => _preferences.getString(_theme);

  @override
  String? readLastDarkTheme() => _preferences.getString(_lastDark);

  @override
  int? readColor() => _preferences.getInt(_color);

  @override
  String? readTreeDirection() => _preferences.getString(_treeDirection);

  @override
  Future<void> saveTheme(String theme, {required String lastDarkTheme}) async {
    await _preferences.setString(_theme, theme);
    await _preferences.setString(_lastDark, lastDarkTheme);
  }

  @override
  Future<void> saveColor(int color) => _preferences.setInt(_color, color);

  @override
  Future<void> saveTreeDirection(String direction) =>
      _preferences.setString(_treeDirection, direction);
}
