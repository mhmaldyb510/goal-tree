import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/card_list.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubits/language_cubit.dart';
import '../language_texts.dart';
import '../widgets/settings_row.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final picked = context.watch<LanguageCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: context.tr(LocaleKeys.settings)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              CardList(
                children: [
                  SettingsRow(
                    title: context.tr(LocaleKeys.account),
                    value: context.tr(LocaleKeys.your_name_email_and_account),
                    onTap: () => context.push(AppRoutes.account),
                  ),
                  SettingsRow(
                    title: context.tr(LocaleKeys.language),
                    value: picked == null
                        ? context.tr(LocaleKeys.same_as_phone)
                        : context.languageName(picked),
                    onTap: () => context.push(AppRoutes.language),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
