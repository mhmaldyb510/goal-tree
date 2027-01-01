import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/bottom_bar.dart';
import '../../../../../core/widgets/show_app_message.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/datasources/mermaid_file_data_source.dart';

/// Copy and save. Both are off while there is nothing to export.
class ExportActions extends StatelessWidget {
  const ExportActions({super.key, required this.text, required this.fileName});

  final String text;
  final String fileName;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.tr(LocaleKeys.copied);
    final blocked = context.tr(
      LocaleKeys.copying_was_blocked_select_the_text_to_c,
    );
    try {
      await Clipboard.setData(ClipboardData(text: text));
      showAppMessage(messenger, copied, isSuccess: true);
    } on PlatformException {
      // A very long text can be more than the clipboard takes.
      showAppMessage(messenger, blocked);
    }
  }

  Future<void> _save(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final files = context.read<MermaidFileDataSource>();
    final saved = context.tr(
      LocaleKeys.saved_file,
      namedArgs: {'file': fileName},
    );
    final failed = context.tr(LocaleKeys.the_file_could_not_be_saved);
    try {
      if (await files.save(fileName: fileName, text: text)) {
        showAppMessage(messenger, saved, isSuccess: true);
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      showAppMessage(messenger, failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = text.isEmpty;

    return BottomBar(
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: isEmpty ? null : () => _copy(context),
              child: Text(context.tr(LocaleKeys.copy_text)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: isEmpty ? null : () => _save(context),
              child: Text(context.tr(LocaleKeys.save_mmd_file)),
            ),
          ),
        ],
      ),
    );
  }
}
