import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../../../../generated/locale_keys.g.dart';

/// A proverb, tied to one of the goals when there is one.
class QuoteRow extends StatefulWidget {
  const QuoteRow({super.key, required this.goalTitles});

  final List<String> goalTitles;

  static const proverbs = [
    (LocaleKeys.drop_by_drop_a_river_is_formed, LocaleKeys.afghan_proverb),
    (LocaleKeys.fall_seven_times_stand_up_eight, LocaleKeys.japanese_proverb),
    (LocaleKeys.the_best_time_to_plant_a_tree_was_twenty, LocaleKeys.proverb),
  ];

  @override
  State<QuoteRow> createState() => _QuoteRowState();
}

class _QuoteRowState extends State<QuoteRow> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final (text, author) = QuoteRow.proverbs[_index % QuoteRow.proverbs.length];
    final titles = widget.goalTitles;
    final by = titles.isEmpty
        ? context.tr(author)
        : context.tr(
            LocaleKeys.by_for_goal,
            namedArgs: {
              'by': context.tr(author),
              'goal': titles[_index % titles.length],
            },
          );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr(text), style: theme.textTheme.bodyStrong),
              const SizedBox(height: 2),
              Text(
                by,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        RoundIconButton(
          icon: Icons.refresh_rounded,
          label: context.tr(LocaleKeys.show_another_quote),
          onPressed: () => setState(() => _index++),
        ),
      ],
    );
  }
}
