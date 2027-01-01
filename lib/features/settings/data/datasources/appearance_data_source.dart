/// Where the look of the app is remembered. It stays on the phone, so it works
/// before sign-in.
abstract interface class AppearanceDataSource {
  String? readTheme();

  String? readLastDarkTheme();

  int? readColor();

  String? readTreeDirection();

  Future<void> saveTheme(String theme, {required String lastDarkTheme});

  Future<void> saveColor(int color);

  Future<void> saveTreeDirection(String direction);
}
