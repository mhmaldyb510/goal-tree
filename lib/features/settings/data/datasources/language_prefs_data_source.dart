import 'package:shared_preferences/shared_preferences.dart';

import 'language_data_source.dart';

class LanguagePrefsDataSource implements LanguageDataSource {
  LanguagePrefsDataSource(this._preferences);

  static const _key = 'language.code';

  final SharedPreferences _preferences;

  @override
  String? get code => _preferences.getString(_key);

  @override
  Future<void> save(String? code) => code == null
      ? _preferences.remove(_key)
      : _preferences.setString(_key, code);
}
