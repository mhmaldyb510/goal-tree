import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/utils/region_format.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/language_cubit.dart';
import '../../cubits/region_cubit.dart';
import '../../language_texts.dart';
import '../choice_row.dart';
import '../settings_row.dart';

/// Language, and how times, dates and numbers are written.
class RegionSection extends StatelessWidget {
  const RegionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final picked = context.watch<LanguageCubit>().state;
    final region = context.watch<RegionCubit>().state;
    final language = context.locale.languageCode;
    final cubit = context.read<RegionCubit>();
    const padding = EdgeInsets.all(16);
    final sample = DateTime(2027, 6, 30);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.language_and_region)),
        CardList(
          children: [
            SettingsRow(
              title: context.tr(LocaleKeys.language),
              value: picked == null
                  ? context.tr(LocaleKeys.same_as_phone)
                  : context.languageName(picked),
              onTap: () => context.push(AppRoutes.language),
            ),
            Padding(
              padding: padding,
              child: ChoiceRow<ClockChoice>(
                title: context.tr(LocaleKeys.clock),
                options: {
                  ClockChoice.twelve: context.tr(LocaleKeys.k_12_hour),
                  ClockChoice.twentyFour: context.tr(LocaleKeys.k_24_hour),
                },
                selected: region.clockFor(language),
                onSelected: cubit.chooseClock,
              ),
            ),
            if (language == 'en')
              Padding(
                padding: padding,
                child: ChoiceRow<DateOrder>(
                  title: context.tr(LocaleKeys.dates),
                  options: {
                    DateOrder.monthFirst: DateFormat.MMMd('en_US')
                        .format(sample),
                    DateOrder.dayFirst: DateFormat.MMMd('en_GB').format(sample),
                  },
                  selected: region.dateOrder,
                  onSelected: cubit.chooseDateOrder,
                ),
              ),
            if (language == 'ar')
              Padding(
                padding: padding,
                child: ChoiceRow<DigitStyle>(
                  title: context.tr(LocaleKeys.numbers),
                  options: const {
                    // Samples of each script, the same in every language.
                    DigitStyle.western: '123',
                    DigitStyle.arabic: '١٢٣',
                  },
                  selected: region.digits,
                  onSelected: cubit.chooseDigits,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
