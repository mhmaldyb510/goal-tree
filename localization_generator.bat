@echo off
rem Regenerates lib/generated/locale_keys.g.dart from assets/translations.
dart run easy_localization:generate -S assets/translations -f keys -o locale_keys.g.dart -O lib/generated
