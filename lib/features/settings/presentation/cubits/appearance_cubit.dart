import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/tree_layout/tree_layout.dart';
import '../../../../core/utils/app_colors.dart';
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
          color: _source.readColor() ?? AppColors.brand,
          treeDirection:
              TreeDirection.values.asNameMap()[_source.readTreeDirection()] ??
              TreeDirection.down,
        ),
      );

  final AppearanceDataSource _source;

  void choose(ThemeChoice theme) {
    final isDarkChoice =
        theme == ThemeChoice.dark || theme == ThemeChoice.black;
    final next = state.copyWith(
      theme: theme,
      lastDark: isDarkChoice ? theme : null,
    );
    emit(next);
    _source.saveTheme(next.theme.name, lastDarkTheme: next.lastDark.name);
  }

  /// The sun and moon button: light, or back to the last dark theme used.
  void toggle({required bool isDarkNow}) =>
      choose(isDarkNow ? ThemeChoice.light : state.lastDark);

  void paint(int color) {
    emit(state.copyWith(color: color));
    _source.saveColor(color);
  }

  void grow(TreeDirection direction) {
    emit(state.copyWith(treeDirection: direction));
    _source.saveTreeDirection(direction.name);
  }

  void toggleTreeDirection() => grow(
    state.treeDirection == TreeDirection.down
        ? TreeDirection.across
        : TreeDirection.down,
  );
}
