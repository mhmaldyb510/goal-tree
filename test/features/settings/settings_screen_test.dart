import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/theme/app_palette.dart';
import 'package:goal_tree/core/utils/app_colors.dart';
import 'package:goal_tree/core/utils/app_locales.dart';
import 'package:goal_tree/features/settings/presentation/widgets/appearance/own_color_panel.dart';
import 'package:goal_tree/features/tree/presentation/widgets/overlay/tree_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_app.dart';

Color background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first))
        .scaffoldBackgroundColor;

Color fill(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first))
        .extension<AppPalette>()!
        .fill;

Future<void> openSettings(
  WidgetTester tester, [
  String tab = 'Settings',
]) async {
  await tester.tap(find.text(tab).last);
  await tester.pumpAndSettle();
}

Future<void> tapInSettings(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Closes the app and opens it again with what it had saved.
Future<void> restart(
  WidgetTester tester, {
  Locale locale = AppLocales.english,
}) async {
  final stored = await SharedPreferences.getInstance();
  final saved = {for (final key in stored.getKeys()) key: stored.get(key)!};
  await tester.pumpWidget(const SizedBox());
  await pumpApp(tester, locale: locale, preferences: saved);
}

void main() {
  testWidgets('a picked theme applies at once and survives a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);

    await tapInSettings(tester, find.text('Black'));

    final black = AppPalette.fromSeed(AppColors.brand, PaletteMode.black);
    expect(background(tester), black.bg);
    expect(find.text('Saves power on phones with an OLED screen.'), findsOne);

    await restart(tester);
    expect(background(tester), black.bg);
  });

  testWidgets('a picked color repaints the app and survives a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);

    await tapInSettings(tester, find.bySemanticsLabel('Violet'));

    final violet = AppPalette.fromSeed(AppColors.violet, PaletteMode.light);
    expect(fill(tester), violet.fill);

    await restart(tester);
    expect(fill(tester), violet.fill);
  });

  testWidgets('a color code of one\'s own is applied, a bad one is refused', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapInSettings(tester, find.bySemanticsLabel('Choose your own color'));
    final field = find.descendant(
      of: find.byType(OwnColorPanel),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();

    await tester.enterText(field, '08a');
    await tester.pumpAndSettle();
    final own = AppPalette.fromSeed(0x0088AA, PaletteMode.light);
    expect(fill(tester), own.fill);

    await tester.enterText(field, 'blue');
    await tester.pumpAndSettle();
    expect(find.text('Use a code like #2563EB.'), findsOne);
    expect(fill(tester), own.fill);

    await restart(tester);
    expect(fill(tester), own.fill);
  });

  testWidgets('the tree grows the way settings say, after a restart too', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapInSettings(tester, find.text('Across'));
    await restart(tester);

    await tester.tap(find.text('Move to the USA').first);
    await tester.pumpAndSettle();

    expect(
      tester.widget<TreeToolbar>(find.byType(TreeToolbar)).direction.name,
      'across',
    );
  });

  testWidgets('the clock and date order change how times and dates read', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);

    await tapInSettings(tester, find.text('24-hour'));
    await tapInSettings(tester, find.text('30 Jun'));
    await restart(tester);
    await openSettings(tester);
    await tapInSettings(tester, find.text('Language'));

    final sample = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .firstWhere((text) => RegExp(r'\d{2}:\d{2}').hasMatch(text));
    expect(sample, isNot(contains('M ')));
    expect(sample, isNot(endsWith('M')));
    // Day before month.
    expect(sample, matches(RegExp(r'^\d{1,2} \w{3} \d{4}')));
  });

  testWidgets('Arabic digits are used everywhere once picked', (tester) async {
    await pumpApp(tester, locale: AppLocales.arabic);
    await openSettings(tester, 'الإعدادات');

    await tapInSettings(tester, find.text('١٢٣'));
    await restart(tester, locale: AppLocales.arabic);

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .toList();
    expect(texts.where((text) => text.contains(RegExp('[0-9]'))), isEmpty);
    expect(texts.where((text) => text.contains(RegExp('[٠-٩]'))), isNotEmpty);
  });
}
