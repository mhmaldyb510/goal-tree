import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_locales.dart';
import '../generated/locale_keys.g.dart';
import 'app_router.dart';

class GoalTreeApp extends StatefulWidget {
  const GoalTreeApp({super.key});

  @override
  State<GoalTreeApp> createState() => _GoalTreeAppState();
}

class _GoalTreeAppState extends State<GoalTreeApp> {
  final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic =
        context.locale.languageCode == AppLocales.arabic.languageCode;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr(LocaleKeys.app_name),
      localizationsDelegates: [
        // easy_localization's own delegate. Its Material ones belong to the
        // old Material library, so material_ui's are used instead.
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: buildAppTheme(PaletteMode.light, isArabic: isArabic),
      darkTheme: buildAppTheme(PaletteMode.dark, isArabic: isArabic),
      routerConfig: _router,
    );
  }
}
