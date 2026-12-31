import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../auth_texts.dart';
import '../../cubits/sign_in_cubit.dart';
import '../../cubits/sign_in_state.dart';
import 'credentials_fields.dart';
import 'sign_in_buttons.dart';
import 'sign_in_intro.dart';

/// The fields and what is checked before anything is sent.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _joining = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _checkEmail() {
    final email = _email.text.trim();
    if (email.isEmpty) return LocaleKeys.type_your_email_first;
    return RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)
        ? null
        : LocaleKeys.that_email_looks_wrong;
  }

  void _submit() {
    final password = _password.text;
    setState(() {
      _emailError = _checkEmail();
      _passwordError = password.isEmpty
          ? LocaleKeys.type_your_password
          : (_joining && password.length < 6)
          ? LocaleKeys.use_at_least_6_characters
          : null;
    });
    if (_emailError != null || _passwordError != null) return;
    context.read<SignInCubit>().submit(
      _email.text.trim(),
      password,
      joining: _joining,
    );
  }

  void _forgot() {
    setState(() {
      _emailError = _checkEmail();
      _passwordError = null;
    });
    if (_emailError != null) return;
    context.read<SignInCubit>().resetPassword(_email.text.trim());
  }

  void _typing() {
    if (_emailError != null || _passwordError != null) {
      setState(() => _emailError = _passwordError = null);
    }
    context.read<SignInCubit>().clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<SignInCubit>().state;
    final busy = state is SignInBusy;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        const SignInIntro(),
        const SizedBox(height: 18),
        CredentialsFields(
          email: _email,
          password: _password,
          emailError: _emailError == null ? null : context.tr(_emailError!),
          passwordError: _passwordError == null
              ? null
              : context.tr(_passwordError!),
          isNewAccount: _joining,
          onChanged: _typing,
          onSubmit: _submit,
        ),
        if (!_joining)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: busy ? null : _forgot,
              child: Text(context.tr(LocaleKeys.forgot_password)),
            ),
          )
        else
          const SizedBox(height: 16),
        if (state case SignInFailed(:final failure))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              context.failureText(failure),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.extension<AppPalette>()!.err,
              ),
            ),
          ),
        SignInButtons(
          isNewAccount: _joining,
          isBusy: busy,
          onSubmit: _submit,
          onGoogle: context.read<SignInCubit>().google,
          onSwap: () {
            setState(() => _joining = !_joining);
            _typing();
          },
        ),
      ],
    );
  }
}
