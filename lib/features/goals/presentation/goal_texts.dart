import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../generated/locale_keys.g.dart';
import '../data/models/goal_forest.dart';
import '../data/models/goal_rules.dart';
import '../../../core/utils/app_formats.dart';

/// Sentences built from a goal's state.
extension GoalTexts on BuildContext {
  String stepCount(GoalForest forest, String id) {
    if (!forest.hasChildren(id)) {
      return tr(forest.isDone(id) ? LocaleKeys.done : LocaleKeys.no_steps_yet);
    }
    final count = forest.stepCountOf(id);
    return tr(
      LocaleKeys.a_of_b_done,
      namedArgs: {'a': number(count.done), 'b': number(count.total)},
    );
  }

  /// What a goal's card warns about, if anything.
  String? quietWarning(GoalForest forest, String goalId) {
    final quiet = forest.stalledWarningOf(goalId);
    if (quiet == null) return null;
    final days = forest.quietDaysOf(quiet.id);
    return quiet.id == goalId
        ? counted(LocaleKeys.quiet_for_n_days, days)
        : counted(
            LocaleKeys.title_quiet_for_n_days,
            days,
            namedArgs: {'title': quiet.title},
          );
  }
}
