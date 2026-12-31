import 'dart:ui';

abstract final class AppLocales {
  static const english = Locale('en');
  static const arabic = Locale('ar');
  static const spanish = Locale('es');
  static const french = Locale('fr');
  static const supported = [english, arabic, spanish, french];
  static const translationsPath = 'assets/translations';
}
