@echo off
rem Regenerates lib/generated/locale_keys.g.dart from assets/translations.
call dart run easy_localization:generate -S assets/translations -f keys -o locale_keys.g.dart -O lib/generated || exit /b 1
rem Formatted here, so that formatting lib/ later changes nothing.
call dart format lib/generated
