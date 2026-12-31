import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_formats.dart';
import '../../../../core/utils/app_locales.dart';
import '../../../../core/widgets/card_list.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubits/language_cubit.dart';
import '../language_texts.dart';
import '../widgets/language_option.dart';

/// The phone's language, or one picked for this app.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  Future<void> _pick(BuildContext context, String? code) async {
    await context.read<LanguageCubit>().choose(code);
    if (!context.mounted) return;
    if (code != null) {
      await context.setLocale(Locale(code));
      return;
    }
    await context.resetLocale();
    // Forgotten, so a later change of the phone's language is followed.
    if (context.mounted) await context.deleteSaveLocale();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final picked = context.watch<LanguageCubit>().state;
    final phone = context.deviceLocale.languageCode;
    final now = DateTime.now();

    return PageScaffold(
      header: ScreenHeader(
        title: context.tr(LocaleKeys.language),
        leading: RoundIconButton(
          icon: Icons.arrow_back_rounded,
          label: context.tr(LocaleKeys.back),
          onPressed: context.pop,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          CardList(
            children: [
              LanguageOption(
                title: context.tr(LocaleKeys.same_as_phone),
                subtitle: context.languageName(phone),
                isPicked: picked == null,
                onTap: () => _pick(context, null),
              ),
              for (final locale in AppLocales.supported)
                LanguageOption(
                  title: context.languageName(locale.languageCode),
                  isPicked: picked == locale.languageCode,
                  onTap: () => _pick(context, locale.languageCode),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            context.tr(LocaleKeys.dates_and_times_will_look_like_this),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.extension<AppPalette>()!.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              context.date(now, full: true),
              TimeOfDay.fromDateTime(now).format(context),
            ].join(context.tr(LocaleKeys.k_)),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
