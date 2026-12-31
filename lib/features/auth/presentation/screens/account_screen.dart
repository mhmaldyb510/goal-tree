import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/data/datasources/node_data_source.dart';
import '../../../goals/data/datasources/sync_data_source.dart';
import '../../data/datasources/auth_data_source.dart';
import '../cubits/account_cubit.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../widgets/account/account_body.dart';

/// Name, email, ways of signing in, syncing, signing out and deleting.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccountCubit(
        context.read<AuthDataSource>(),
        context.read<SyncDataSource>(),
        context.read<NodeDataSource>(),
      ),
      child: PageScaffold(
        header: ScreenHeader(
          title: context.tr(LocaleKeys.account),
          leading: RoundIconButton(
            icon: Icons.arrow_back_rounded,
            label: context.tr(LocaleKeys.back),
            onPressed: context.pop,
          ),
        ),
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) => switch (state) {
            AuthSignedIn(:final user) => AccountBody(user: user),
            // The redirect to sign-in is on its way.
            AuthSignedOut() => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }
}
