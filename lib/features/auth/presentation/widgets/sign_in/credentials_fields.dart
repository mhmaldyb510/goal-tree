import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Email and password.
class CredentialsFields extends StatelessWidget {
  const CredentialsFields({
    super.key,
    required this.email,
    required this.password,
    required this.emailError,
    required this.passwordError,
    required this.isNewAccount,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController email;
  final TextEditingController password;
  final String? emailError;
  final String? passwordError;
  final bool isNewAccount;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(
            context.tr(LocaleKeys.email),
            child: TextField(
              controller: email,
              // Addresses read left to right in every language.
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(errorText: emailError),
            ),
          ),
          const SizedBox(height: 16),
          FieldLabel(
            context.tr(LocaleKeys.password),
            child: TextField(
              controller: password,
              obscureText: true,
              autofillHints: [
                isNewAccount
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(errorText: passwordError),
            ),
          ),
        ],
      ),
    );
  }
}
