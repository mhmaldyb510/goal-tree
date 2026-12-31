import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_locales.dart';
import '../core/widgets/system_bars.dart';
import '../features/goals/data/datasources/node_data_source.dart';
import '../features/goals/data/repositories/node_repository.dart';
import '../features/goals/presentation/cubits/goals_cubit.dart';
import '../features/settings/data/datasources/appearance_data_source.dart';
import '../features/settings/presentation/cubits/appearance.dart';
import '../features/settings/presentation/cubits/appearance_cubit.dart';
import '../features/tree/presentation/cubits/tree_view_cubit.dart';
import '../generated/locale_keys.g.dart';
import 'app_router.dart';

class GoalTreeApp extends StatefulWidget {
  const GoalTreeApp({super.key, required this.nodes, required this.appearance});

  final NodeDataSource nodes;
  final AppearanceDataSource appearance;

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
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GoalsCubit(NodeRepository(widget.nodes))),
        BlocProvider(create: (_) => AppearanceCubit(widget.appearance)),
        BlocProvider(create: (_) => TreeViewCubit()),
      ],
      child: BlocBuilder<AppearanceCubit, Appearance>(builder: _app),
    );
  }

  Widget _app(BuildContext context, Appearance appearance) {
    final isArabic =
        context.locale.languageCode == AppLocales.arabic.languageCode;
    final isBlack =
        appearance.theme == ThemeChoice.black ||
        (appearance.theme == ThemeChoice.auto &&
            appearance.lastDark == ThemeChoice.black);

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
      darkTheme: buildAppTheme(
        isBlack ? PaletteMode.black : PaletteMode.dark,
        isArabic: isArabic,
      ),
      themeMode: switch (appearance.theme) {
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark || ThemeChoice.black => ThemeMode.dark,
        ThemeChoice.auto => ThemeMode.system,
      },
      builder: (context, child) => SystemBars(child: child!),
      routerConfig: _router,
    );
  }
}
