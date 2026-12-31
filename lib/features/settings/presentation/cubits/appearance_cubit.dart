import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/appearance_data_source.dart';
import 'appearance.dart';

class AppearanceCubit extends Cubit<Appearance> {
  AppearanceCubit(this._source)
    : super(
        Appearance(
          theme:
              ThemeChoice.values.asNameMap()[_source.readTheme()] ??
              ThemeChoice.light,
          lastDark:
              ThemeChoice.values.asNameMap()[_source.readLastDarkTheme()] ??
              ThemeChoice.dark,
        ),
      );

  final AppearanceDataSource _source;

  void choose(ThemeChoice theme) {
    final isDarkChoice =
        theme == ThemeChoice.dark || theme == ThemeChoice.black;
    final next = Appearance(
      theme: theme,
      lastDark: isDarkChoice ? theme : state.lastDark,
    );
    emit(next);
    _source.saveTheme(next.theme.name, lastDarkTheme: next.lastDark.name);
  }

  /// The sun and moon button: light, or back to the last dark theme used.
  void toggle({required bool isDarkNow}) =>
      choose(isDarkNow ? ThemeChoice.light : state.lastDark);
}
