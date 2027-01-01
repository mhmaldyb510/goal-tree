enum ClockChoice { twelve, twentyFour }

enum DateOrder { monthFirst, dayFirst }

enum DigitStyle { western, arabic }

/// How times, dates and numbers are written, on top of the app's language.
class RegionFormat {
  const RegionFormat({
    this.clock,
    this.dateOrder = DateOrder.monthFirst,
    this.digits = DigitStyle.western,
  });

  /// Null follows the language.
  final ClockChoice? clock;

  /// Only English offers the choice.
  final DateOrder dateOrder;

  /// Only Arabic offers the choice.
  final DigitStyle digits;

  ClockChoice clockFor(String language) =>
      clock ??
      (language == 'en' || language == 'ar'
          ? ClockChoice.twelve
          : ClockChoice.twentyFour);

  bool usesArabicDigits(String language) =>
      language == 'ar' && digits == DigitStyle.arabic;

  RegionFormat copyWith({
    ClockChoice? clock,
    DateOrder? dateOrder,
    DigitStyle? digits,
  }) => RegionFormat(
    clock: clock ?? this.clock,
    dateOrder: dateOrder ?? this.dateOrder,
    digits: digits ?? this.digits,
  );

  @override
  bool operator ==(Object other) =>
      other is RegionFormat &&
      other.clock == clock &&
      other.dateOrder == dateOrder &&
      other.digits == digits;

  @override
  int get hashCode => Object.hash(clock, dateOrder, digits);
}
