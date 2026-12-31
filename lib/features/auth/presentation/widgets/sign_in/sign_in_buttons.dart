import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../generated/locale_keys.g.dart';

/// Sign in or create the account, use Google, or switch between the two.
class SignInButtons extends StatelessWidget {
  const SignInButtons({
    super.key,
    required this.isNewAccount,
    required this.isBusy,
    required this.onSubmit,
    required this.onGoogle,
    required this.onSwap,
  });

  final bool isNewAccount;
  final bool isBusy;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: isBusy ? null : onSubmit,
          child: Text(
            context.tr(
              isNewAccount ? LocaleKeys.create_account : LocaleKeys.sign_in_2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: isBusy ? null : onGoogle,
          child: Text(context.tr(LocaleKeys.use_google)),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onSwap,
          child: Text(
            context.tr(
              isNewAccount
                  ? LocaleKeys.i_already_have_an_account
                  : LocaleKeys.new_here_create_an_account,
            ),
          ),
        ),
      ],
    );
  }
}
