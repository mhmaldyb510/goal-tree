import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../generated/locale_keys.g.dart';
import 'app_message_content.dart';

const appMessageDuration = Duration(seconds: 6);

/// Shows a short message above the tab bar, with an Undo button when the change
/// can be taken back.
void showAppMessage(
  BuildContext context,
  String text, {
  bool isSuccess = false,
  VoidCallback? onUndo,
}) {
  ScaffoldMessenger.of(context)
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
                label: context.tr(LocaleKeys.undo),
                onPressed: onUndo,
              ),
      ),
    );
}
