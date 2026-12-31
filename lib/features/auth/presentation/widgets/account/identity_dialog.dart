import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../generated/locale_keys.g.dart';

/// Asks to sign in again before a sensitive change. With a password it pops the
/// password; for a Google account it pops an empty string, and Google asks next.
class IdentityDialog extends StatefulWidget {
  const IdentityDialog({super.key, required this.hasPassword});

  final bool hasPassword;

  @override
  State<IdentityDialog> createState() => _IdentityDialogState();
}

class _IdentityDialogState extends State<IdentityDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (widget.hasPassword && _password.text.isEmpty) return;
    Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr(LocaleKeys.sign_in_again_to_continue)),
      content: widget.hasPassword
          ? TextField(
              controller: _password,
              obscureText: true,
              autofocus: true,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _confirm(),
              decoration: InputDecoration(
                hintText: context.tr(LocaleKeys.password),
              ),
            )
          : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr(LocaleKeys.cancel)),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(context.tr(LocaleKeys.confirm)),
        ),
      ],
    );
  }
}
