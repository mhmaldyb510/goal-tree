import 'package:easy_localization/easy_localization.dart'
    show BuildContextEasyLocalizationExtension, DateFormat, NumberFormat;
import 'package:flutter/widgets.dart';

import '../widgets/region_scope.dart';
import 'region_format.dart';

/// Numbers, dates and times in the app's language and the chosen formats.
extension AppFormats on BuildContext {
  RegionFormat get region => RegionScope.of(this);

  String percent(int value) =>
      NumberFormat.percentPattern(_numberLocale).format(value / 100);

  String number(int value) =>
      NumberFormat.decimalPattern(_numberLocale).format(value);

  /// A sentence about [n] things, in the language's plural form.
  String counted(String key, int n, {Map<String, String>? namedArgs}) => plural(
    key,
    n,
    name: 'n',
    namedArgs: namedArgs,
    format: NumberFormat.decimalPattern(_numberLocale),
  );

  /// The year is left out for dates in the current year, unless [full].
  String date(DateTime value, {bool full = false}) {
    final language = locale.languageCode;
    // Day before month is how British English writes it.
    final tag = language == 'en' && region.dateOrder == DateOrder.dayFirst
        ? 'en_GB'
        : language;
    final format = full || value.year != DateTime.now().year
        ? DateFormat.yMMMd(tag)
        : DateFormat.MMMd(tag);
    format.useNativeDigits = false;
    return _digits(format.format(value));
  }

  String time(int hour, int minute) {
    final language = locale.languageCode;
    final format = DateFormat(
      region.clockFor(language) == ClockChoice.twelve ? 'h:mm a' : 'HH:mm',
      language,
    );
    format.useNativeDigits = false;
    return _digits(format.format(DateTime(2000, 1, 1, hour, minute)));
  }

  /// Egypt's Arabic writes numbers with Arabic digits, plain Arabic does not.
  String get _numberLocale => region.usesArabicDigits(locale.languageCode)
      ? 'ar_EG'
      : locale.languageCode;

  String _digits(String text) => region.usesArabicDigits(locale.languageCode)
      ? text.replaceAllMapped(
          RegExp('[0-9]'),
          (match) => String.fromCharCode(0x0660 + int.parse(match[0]!)),
        )
      : text;
}
