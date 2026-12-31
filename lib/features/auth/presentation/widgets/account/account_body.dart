import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/app_user.dart';
import '../../cubits/account_cubit.dart';
import '../../cubits/account_state.dart';
import 'account_actions.dart';
import 'account_fields.dart';
import 'sign_in_methods.dart';
import 'sync_switch.dart';

class AccountBody extends StatelessWidget {
  const AccountBody({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    final state = context.watch<AccountCubit>().state;
    final idle = state is AccountReady;
    final actions = AccountActions(context, user);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        AccountFields(
          name: user.name,
          email: user.email,
          onName: actions.rename,
          onEmail: actions.changeEmail,
        ),
        const SizedBox(height: 20),
        SectionTitle(context.tr(LocaleKeys.sign_in)),
        SignInMethods(user: user, enabled: idle),
        const SizedBox(height: 16),
        SyncSwitch(state: state),
        const SizedBox(height: 24),
        if (!idle) const Center(child: CircularProgressIndicator()),
        OutlinedButton(
          onPressed: idle ? actions.signOut : null,
          child: Text(context.tr(LocaleKeys.sign_out)),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: palette.err),
          onPressed: idle ? actions.deleteAccount : null,
          child: Text(context.tr(LocaleKeys.delete_account)),
        ),
      ],
    );
  }
}
