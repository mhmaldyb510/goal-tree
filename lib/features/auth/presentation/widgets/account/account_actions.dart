import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/show_app_message.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/auth_failure.dart';
import '../../auth_texts.dart';
import '../../cubits/account_cubit.dart';
import 'confirm_dialog.dart';
import 'identity_dialog.dart';

/// What the account screen's taps do: ask first where needed, then say how it
/// went.
class AccountActions {
  const AccountActions(this.context, this.user);

  final BuildContext context;
  final AppUser user;

  AccountCubit get _cubit => context.read<AccountCubit>();

  /// Shows why it failed, or [done] if it did not.
  void _report(AuthFailure? failure, [String? done]) {
    final text = failure == null ? done : context.failureText(failure);
    if (text == null) return;
    showAppMessage(
      ScaffoldMessenger.of(context),
      text,
      isSuccess: failure == null,
    );
  }

  Future<String?> _askPassword() => showDialog<String>(
    context: context,
    builder: (_) => IdentityDialog(hasPassword: user.hasPassword),
  );

  Future<bool> rename(String name) async {
    final failure = await _cubit.rename(name);
    if (context.mounted) _report(failure);
    return failure == null;
  }

  Future<void> changeEmail(String email) async {
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      _report(AuthFailure.invalidEmail);
      return;
    }
    final password = await _askPassword();
    if (password == null || !context.mounted) return;
    final failure = await _cubit.changeEmail(
      email,
      password: user.hasPassword ? password : null,
    );
    if (!context.mounted) return;
    _report(
      failure,
      context.tr(
        LocaleKeys.open_the_link_sent_to_email,
        namedArgs: {'email': email},
      ),
    );
  }

  Future<void> sendReset() async {
    final failure = await _cubit.sendReset(user.email);
    if (!context.mounted) return;
    _report(
      failure,
      context.tr(
        LocaleKeys.reset_link_sent_to_email,
        namedArgs: {'email': user.email},
      ),
    );
  }

  Future<void> toggleGoogle() async {
    final failure = await _cubit.setGoogle(connected: !user.hasGoogle);
    if (context.mounted) _report(failure);
  }

  Future<void> signOut() async {
    final cubit = _cubit;
    if (await cubit.hasUnsentChanges()) {
      if (!context.mounted) return;
      final goOn = await showDialog<bool>(
        context: context,
        builder: (context) => ConfirmDialog(
          title: context.tr(LocaleKeys.changes_not_uploaded),
          message: context.tr(LocaleKeys.they_may_be_lost_if_you_sign_out),
          keep: context.tr(LocaleKeys.cancel),
          confirm: context.tr(LocaleKeys.sign_out_anyway),
        ),
      );
      if (goOn != true) return;
    }
    await cubit.signOut();
  }

  Future<void> deleteAccount() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: context.tr(LocaleKeys.delete_your_account),
        message: context.tr(
          LocaleKeys.this_deletes_your_account_every_goal_and,
        ),
        keep: context.tr(LocaleKeys.keep_account),
        confirm: context.tr(LocaleKeys.delete_it),
      ),
    );
    if (sure != true || !context.mounted) return;
    final password = await _askPassword();
    if (password == null || !context.mounted) return;
    final failure = await _cubit.deleteAccount(
      password: user.hasPassword ? password : null,
    );
    if (context.mounted) _report(failure);
  }
}
