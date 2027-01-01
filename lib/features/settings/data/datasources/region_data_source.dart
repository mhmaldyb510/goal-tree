/// Where the chosen clock, date order and digits are remembered, on the phone.
abstract interface class RegionDataSource {
  String? readClock();

  String? readDateOrder();

  String? readDigits();

  Future<void> saveClock(String clock);

  Future<void> saveDateOrder(String order);

  Future<void> saveDigits(String digits);
}
