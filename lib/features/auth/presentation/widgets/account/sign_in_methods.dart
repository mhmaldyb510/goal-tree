import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/card_list.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/app_user.dart';
import 'account_actions.dart';
import 'account_row.dart';

/// The password and the accounts that can sign this person in.
class SignInMethods extends StatelessWidget {
  const SignInMethods({super.key, required this.user, required this.enabled});

  final AppUser user;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final actions = AccountActions(context, user);

    return CardList(
      children: [
        if (user.hasPassword)
          AccountRow(
            title: context.tr(LocaleKeys.password),
            action: context.tr(LocaleKeys.email_a_reset_link),
            onTap: enabled ? actions.sendReset : null,
          ),
        AccountRow(
          title: context.tr(LocaleKeys.google),
          note: user.hasGoogle ? context.tr(LocaleKeys.connected) : null,
          action: context.tr(
            user.hasGoogle ? LocaleKeys.disconnect : LocaleKeys.connect,
          ),
          onTap: enabled ? actions.toggleGoogle : null,
        ),
      ],
    );
  }
}
