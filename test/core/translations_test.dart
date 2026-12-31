import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/utils/app_locales.dart';

Map<String, dynamic> _load(String language) => jsonDecode(
  File('${AppLocales.translationsPath}/$language.json').readAsStringSync(),
) as Map<String, dynamic>;

/// The `{name}` placeholders used by a string or by any of its plural forms.
Set<String> _placeholders(Object? value) => {
  for (final form in value is Map ? value.values : [value])
    ...RegExp(r'\{(\w*)\}').allMatches(form as String).map((m) => m[1]!),
};

void main() {
  final languages = [for (final l in AppLocales.supported) l.languageCode];
  final books = {for (final l in languages) l: _load(l)};
  final english = books['en']!;

  test('all four files have the same keys', () {
    for (final language in languages) {
      expect(
        books[language]!.keys.toSet(),
        english.keys.toSet(),
        reason: language,
      );
    }
  });

  test('counted strings are plural in every language', () {
    final counted = english.keys.where((k) => english[k] is Map);
    expect(counted, isNotEmpty);

    for (final key in counted) {
      for (final language in languages) {
        final forms = books[language]![key];
        expect(forms, isA<Map>(), reason: '$language $key');
        expect((forms as Map).keys, contains('other'), reason: key);
      }
      expect(
        (books['ar']![key] as Map).keys,
        containsAll(['one', 'two', 'few', 'many', 'other']),
        reason: key,
      );
    }
  });

  test('every language fills the same placeholders', () {
    for (final key in english.keys) {
      for (final language in languages) {
        expect(
          _placeholders(books[language]![key]),
          _placeholders(english[key]),
          reason: '$language $key',
        );
      }
    }
  });

  test('LocaleKeys is generated from the current files', () {
    final generated = File('lib/generated/locale_keys.g.dart')
        .readAsStringSync();
    final names = RegExp(r"static const (\w+)\s*=")
        .allMatches(generated)
        .map((m) => m[1]!)
        .toSet();

    expect(
      names,
      english.keys.toSet(),
      reason: 'run localization_generator.bat',
    );
  });
}
