import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/region_scope.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import '../../../goals/presentation/cubits/goals_state.dart';
import '../../data/repositories/reminder_repository.dart';
import '../cubits/reminder_settings.dart';
import '../cubits/reminder_settings_cubit.dart';
import '../reminder_words.dart';

/// Plans the notifications again whenever something they say or depend on
/// changes: the goals, the choices, the language or the formats.
class ReminderScheduler extends StatefulWidget {
  const ReminderScheduler({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderScheduler> createState() => _ReminderSchedulerState();
}

class _ReminderSchedulerState extends State<ReminderScheduler>
    with WidgetsBindingObserver {
  var _isWaiting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read only to be told when they change.
    Localizations.localeOf(context);
    RegionScope.of(context);
    _plan();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    context.read<ReminderSettingsCubit>().refreshPermission();
    _plan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// After the frame, once for everything that changed in it.
  void _plan() {
    if (_isWaiting) return;
    _isWaiting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _isWaiting = false;
      if (!mounted) return;
      final goals = context.read<GoalsCubit>().state;
      // Not read yet says nothing about what should be waiting.
      if (goals is! GoalsLoaded) return;
      final settings = context.read<ReminderSettingsCubit>();
      await context.read<ReminderRepository>().schedule(
        goals.forest,
        context.reminderTexts(),
      );
      await settings.refreshPermission();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<GoalsCubit, GoalsState>(listener: (_, _) => _plan()),
        BlocListener<ReminderSettingsCubit, ReminderSettings>(
          listenWhen: (before, after) => before.prefs != after.prefs,
          listener: (_, _) => _plan(),
        ),
      ],
      child: widget.child,
    );
  }
}
