import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_locales.dart';
import '../core/utils/region_format.dart';
import '../core/widgets/region_scope.dart';
import '../core/widgets/system_bars.dart';
import '../features/goals/data/datasources/node_data_source.dart';
import '../features/mermaid/data/datasources/mermaid_file_data_source.dart';
import '../features/reminders/data/datasources/notification_data_source.dart';
import '../features/reminders/data/datasources/reminder_prefs_data_source.dart';
import '../features/reminders/data/repositories/reminder_repository.dart';
import '../features/reminders/presentation/cubits/reminder_settings_cubit.dart';
import '../features/settings/data/datasources/appearance_data_source.dart';
import '../features/settings/presentation/cubits/appearance.dart';
import '../features/settings/presentation/cubits/appearance_cubit.dart';
import '../generated/locale_keys.g.dart';
import '../features/auth/data/datasources/auth_data_source.dart';
import '../features/auth/presentation/cubits/auth_cubit.dart';
import '../features/auth/presentation/cubits/auth_state.dart';
import '../features/goals/data/datasources/sync_data_source.dart';
import '../features/settings/data/datasources/language_data_source.dart';
import '../features/settings/data/datasources/region_data_source.dart';
import '../features/settings/presentation/cubits/language_cubit.dart';
import '../features/settings/presentation/cubits/region_cubit.dart';
import 'app_router.dart';
import 'auth_refresh.dart';

class GoalTreeApp extends StatefulWidget {
  const GoalTreeApp({
    super.key,
    required this.auth,
    required this.nodesFor,
    required this.sync,
    required this.appearance,
    required this.language,
    required this.region,
    required this.notifications,
    required this.reminderPrefs,
    required this.files,
  });

  final AuthDataSource auth;

  /// The goals of one signed-in person.
  final NodeDataSource Function(String userId) nodesFor;
  final SyncDataSource sync;
  final AppearanceDataSource appearance;
  final LanguageDataSource language;
  final RegionDataSource region;
  final NotificationDataSource notifications;
  final ReminderPrefsDataSource reminderPrefs;
  final MermaidFileDataSource files;

  @override
  State<GoalTreeApp> createState() => _GoalTreeAppState();
}

class _GoalTreeAppState extends State<GoalTreeApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// A message left over, such as an Undo, belongs to the person who saw it.
  late final AuthRefresh _refresh = AuthRefresh(
    widget.auth,
    onUserChanged: () => _messenger.currentState?.clearSnackBars(),
  );
  late final GoRouter _router = createAppRouter(
    auth: widget.auth,
    refresh: _refresh,
    nodesFor: widget.nodesFor,
  );

  late final _reminders = ReminderRepository(
    widget.notifications,
    widget.reminderPrefs,
  );

  @override
  void initState() {
    super.initState();
    // Nothing is to be left waiting for someone who is signed out.
    if (widget.auth.currentUser == null) _reminders.cancelAll();
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthDataSource>.value(value: widget.auth),
        RepositoryProvider<SyncDataSource>.value(value: widget.sync),
        RepositoryProvider<ReminderRepository>.value(value: _reminders),
        RepositoryProvider<MermaidFileDataSource>.value(value: widget.files),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(widget.auth)),
          BlocProvider(create: (_) => AppearanceCubit(widget.appearance)),
          BlocProvider(create: (_) => LanguageCubit(widget.language)),
          BlocProvider(create: (_) => RegionCubit(widget.region)),
          BlocProvider(create: (_) => ReminderSettingsCubit(_reminders)),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          listener: (_, state) {
            if (state is AuthSignedOut) _reminders.cancelAll();
          },
          child: BlocBuilder<AppearanceCubit, Appearance>(builder: _app),
        ),
      ),
    );
  }

  Widget _app(BuildContext context, Appearance appearance) {
    final region = context.watch<RegionCubit>().state;
    final isArabic =
        context.locale.languageCode == AppLocales.arabic.languageCode;
    final isBlack =
        appearance.theme == ThemeChoice.black ||
        (appearance.theme == ThemeChoice.auto &&
            appearance.lastDark == ThemeChoice.black);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      onGenerateTitle: (context) => context.tr(LocaleKeys.app_name),
      localizationsDelegates: [
        // easy_localization's own delegate. Its Material ones belong to the
        // old Material library, so material_ui's are used instead.
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: buildAppTheme(
        PaletteMode.light,
        isArabic: isArabic,
        seed: appearance.color,
      ),
      darkTheme: buildAppTheme(
        isBlack ? PaletteMode.black : PaletteMode.dark,
        isArabic: isArabic,
        seed: appearance.color,
      ),
      themeMode: switch (appearance.theme) {
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark || ThemeChoice.black => ThemeMode.dark,
        ThemeChoice.auto => ThemeMode.system,
      },
      builder: (context, child) => _formats(context, region, child!),
      routerConfig: _router,
    );
  }

  /// The chosen formats, for the app and for the system's own time picker.
  Widget _formats(BuildContext context, RegionFormat region, Widget child) {
    final clock = region.clockFor(context.locale.languageCode);
    return RegionScope(
      format: region,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(alwaysUse24HourFormat: clock == ClockChoice.twentyFour),
        child: SystemBars(child: child),
      ),
    );
  }
}
