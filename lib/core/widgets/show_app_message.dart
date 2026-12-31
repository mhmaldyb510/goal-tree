import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../generated/locale_keys.g.dart';
import 'app_message_content.dart';

const appMessageDuration = Duration(seconds: 6);

/// Shows a short message above the bottom bar, with an Undo button when the
/// change can be taken back.
///
/// Takes the messenger, not a context, so it still works when the row that was
/// tapped has gone by the time the change is saved.
void showAppMessage(
  ScaffoldMessengerState messenger,
  String text, {
  bool isSuccess = false,
  VoidCallback? onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: appMessageDuration,
        // With an action, the bar would otherwise stay until dismissed.
        persist: false,
        content: AppMessageContent(text: text, isSuccess: isSuccess),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: messenger.context.tr(LocaleKeys.undo),
                onPressed: onUndo,
              ),
      ),
    );
}
