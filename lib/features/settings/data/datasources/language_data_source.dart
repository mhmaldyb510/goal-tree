/// The language picked in the app. Null follows the phone.
abstract interface class LanguageDataSource {
  String? get code;

  Future<void> save(String? code);
}
