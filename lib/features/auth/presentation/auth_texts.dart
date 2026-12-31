import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../generated/locale_keys.g.dart';
import '../data/models/auth_failure.dart';

extension AuthTexts on BuildContext {
  String failureText(AuthFailure failure) => tr(switch (failure) {
    AuthFailure.invalidEmail => LocaleKeys.that_email_looks_wrong,
    AuthFailure.wrongCredentials => LocaleKeys.wrong_email_or_password,
    AuthFailure.emailInUse => LocaleKeys.this_email_has_an_account,
    AuthFailure.weakPassword => LocaleKeys.use_at_least_6_characters,
    AuthFailure.tooManyAttempts => LocaleKeys.too_many_attempts,
    AuthFailure.offline => LocaleKeys.no_connection,
    AuthFailure.needsRecentSignIn => LocaleKeys.sign_in_again_to_continue,
    AuthFailure.alreadyLinked => LocaleKeys.google_account_already_used,
    AuthFailure.lastProvider => LocaleKeys.keep_one_way_to_sign_in,
    AuthFailure.cancelled ||
    AuthFailure.unknown => LocaleKeys.something_went_wrong,
  });
}
