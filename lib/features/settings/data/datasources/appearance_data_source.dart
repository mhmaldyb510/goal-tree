/// Where the look of the app is remembered. It stays on the phone, so it works
/// before sign-in.
abstract interface class AppearanceDataSource {
  String? readTheme();

  String? readLastDarkTheme();

  Future<void> saveTheme(String theme, {required String lastDarkTheme});
}
