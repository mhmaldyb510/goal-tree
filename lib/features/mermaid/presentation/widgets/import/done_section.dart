import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/import_state.dart';
import 'done_row.dart';

/// The lowest-level steps of each goal, to tick what is already done.
class DoneSection extends StatelessWidget {
  const DoneSection({super.key, required this.review});

  final ImportReviewing review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;
    final forest = review.forest;
    final goals = [
      for (final id in review.chosenIds)
        if (forest.hasChildren(id)) id,
    ];
    if (goals.isEmpty) return const SizedBox.shrink();
    final marked = review.draft.markedCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        SectionTitle(context.tr(LocaleKeys.whats_already_done)),
        Text(
          marked > 0
              ? context.counted(
                  LocaleKeys.the_file_marks_progress_on_n_steps_tap_t,
                  marked,
                )
              : context.tr(LocaleKeys.this_file_doesnt_say_tap_anything_youve),
          style: theme.textTheme.bodyMedium!.copyWith(color: muted),
        ),
        for (final id in goals) ...[
          const SizedBox(height: 14),
          Text(forest.node(id).title, style: theme.textTheme.bodyStrong),
          const SizedBox(height: 6),
          CardList(
            children: [
              for (final step in forest.leavesOf(id))
                DoneRow(id: step.id, title: step.title, percent: step.progress),
            ],
          ),
        ],
      ],
    );
  }
}
