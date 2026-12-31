import 'package:easy_localization/easy_localization.dart'
    show BuildContextEasyLocalizationExtension, DateFormat, NumberFormat;
import 'package:flutter/widgets.dart';

/// Numbers and dates in the app's language. Digits are Western until the person
/// can choose otherwise.
extension AppFormats on BuildContext {
  String percent(int value) =>
      NumberFormat.percentPattern(locale.languageCode).format(value / 100);

  String number(int value) =>
      NumberFormat.decimalPattern(locale.languageCode).format(value);

  /// The year is left out for dates in the current year, unless [full].
  String date(DateTime value, {bool full = false}) {
    final language = locale.languageCode;
    final format = full || value.year != DateTime.now().year
        ? DateFormat.yMMMd(language)
        : DateFormat.MMMd(language);
    format.useNativeDigits = false;
    return format.format(value);
  }
}
