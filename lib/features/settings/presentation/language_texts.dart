import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../generated/locale_keys.g.dart';

extension LanguageTexts on BuildContext {
  /// A language's name for itself.
  String languageName(String code) => tr(switch (code) {
    'ar' => LocaleKeys.language_arabic,
    'es' => LocaleKeys.language_spanish,
    'fr' => LocaleKeys.language_french,
    _ => LocaleKeys.language_english,
  });
}
