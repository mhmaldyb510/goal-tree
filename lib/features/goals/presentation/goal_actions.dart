import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/show_app_message.dart';
import '../../../generated/locale_keys.g.dart';
import 'cubits/goals_cubit.dart';

/// Ticks a step or a whole branch, and offers Undo.
Future<void> setDoneWithUndo(
  BuildContext context,
  String id, {
  required bool done,
}) async {
  final goals = context.read<GoalsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final message = context.tr(
    done ? LocaleKeys.done_one_step_closer : LocaleKeys.marked_as_not_done,
  );
  final before = await goals.setDone(id, done: done);
  showAppMessage(
    messenger,
    message,
    isSuccess: done,
    onUndo: () => goals.restore(before),
  );
}

/// Deletes a node with everything under it, and offers Undo.
Future<void> deleteWithUndo(
  BuildContext context,
  String id, {
  required String title,
}) async {
  final goals = context.read<GoalsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final message = context.tr(
    LocaleKeys.deleted_title,
    namedArgs: {'title': title},
  );
  final removed = await goals.delete(id);
  showAppMessage(messenger, message, onUndo: () => goals.restore(removed));
}
