import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/reminder_prefs.dart';
import '../../data/repositories/reminder_repository.dart';
import 'reminder_settings.dart';

class ReminderSettingsCubit extends Cubit<ReminderSettings> {
  ReminderSettingsCubit(this._repository)
    : super(ReminderSettings(prefs: _repository.readPrefs())) {
    refreshPermission();
  }

  final ReminderRepository _repository;

  /// The person can change the permission in the phone's settings at any time.
  Future<void> refreshPermission() async =>
      _allow(await _repository.isAllowed());

  void change(ReminderPrefs prefs) {
    emit(state.copyWith(prefs: prefs));
    _repository.savePrefs(prefs);
  }

  /// False when the phone itself refuses.
  Future<bool> turnOn() async {
    change(state.prefs.copyWith(enabled: true));
    var allowed = await _repository.isAllowed();
    if (!allowed) allowed = await _repository.requestPermission();
    _allow(allowed);
    return allowed;
  }

  void turnOff() => change(state.prefs.copyWith(enabled: false));

  void _allow(bool allowed) {
    if (!isClosed) emit(state.copyWith(allowed: allowed));
  }
}
