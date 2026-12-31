import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/account_cubit.dart';
import '../../cubits/account_state.dart';

class SyncSwitch extends StatelessWidget {
  const SyncSwitch({super.key, required this.state});

  final AccountState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;

    return AppCard(
      child: SwitchListTile(
        value: state.syncOn,
        onChanged: state is AccountReady
            ? (on) => context.read<AccountCubit>().setSync(on: on)
            : null,
        title: Text(context.tr(LocaleKeys.sync_across_devices)),
        subtitle: Text(
          context.tr(switch ((state.syncOn, state.unsent)) {
            (false, _) => LocaleKeys.sync_is_off_saved_on_this_phone_only,
            (true, true) => LocaleKeys.changes_not_uploaded,
            (true, _) => LocaleKeys.synced_just_now,
          }),
          style: theme.textTheme.bodyMedium!.copyWith(color: muted),
        ),
      ),
    );
  }
}
