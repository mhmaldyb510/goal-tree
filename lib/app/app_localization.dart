import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../core/utils/app_locales.dart';

/// Loads the translations. The app follows the device language until the person
/// picks another one.
class AppLocalization extends StatelessWidget {
  const AppLocalization({super.key, required this.child, this.startLocale});

  final Widget child;

  /// Used by tests, so they do not depend on the machine's language.
  final Locale? startLocale;

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.english,
      startLocale: startLocale,
      path: AppLocales.translationsPath,
      // Arabic needs its "few" and "many" forms.
      ignorePluralRules: false,
      child: child,
    );
  }
}
