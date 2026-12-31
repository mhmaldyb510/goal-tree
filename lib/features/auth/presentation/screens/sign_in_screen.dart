import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/show_app_message.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../data/datasources/auth_data_source.dart';
import '../cubits/sign_in_cubit.dart';
import '../cubits/sign_in_state.dart';
import '../widgets/sign_in/sign_in_form.dart';

/// Signing in and creating an account. Nothing else opens without it.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignInCubit(context.read<AuthDataSource>()),
      child: Scaffold(
        body: SafeArea(
          child: BlocListener<SignInCubit, SignInState>(
            listener: (context, state) {
              if (state case SignInResetSent(:final email)) {
                showAppMessage(
                  ScaffoldMessenger.of(context),
                  context.tr(
                    LocaleKeys.reset_link_sent_to_email,
                    namedArgs: {'email': email},
                  ),
                  isSuccess: true,
                );
              }
            },
            child: const SignInForm(),
          ),
        ),
      ),
    );
  }
}
