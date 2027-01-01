import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/field_label.dart';
import '../../../../../core/widgets/segmented_choice.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../goals/data/models/goal_node.dart';
import '../../cubits/import_cubit.dart';
import '../../cubits/import_state.dart';

/// Several goals can go in as they are, or as steps of one bigger goal.
class JoinChoice extends StatelessWidget {
  const JoinChoice({super.key, required this.review});

  final ImportReviewing review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;
    final import = context.read<ImportCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedChoice<bool>(
          options: {
            false: context.tr(LocaleKeys.keep_separate),
            true: context.tr(LocaleKeys.join_as_one),
          },
          selected: review.isJoinChosen,
          onSelected: import.chooseJoin,
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(
            review.isJoinChosen
                ? LocaleKeys.each_one_becomes_a_sub_goal_of_one_big_g
                : LocaleKeys.each_one_becomes_a_goal_with_its_own_tre,
          ),
          style: theme.textTheme.bodyMedium!.copyWith(color: muted),
        ),
        if (review.isJoinChosen) ...[
          const SizedBox(height: 12),
          FieldLabel(
            context.tr(LocaleKeys.name_of_the_big_goal),
            child: TextFormField(
              initialValue: review.name,
              onChanged: import.rename,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(maxTitleLength),
              ],
              decoration: InputDecoration(
                hintText: context.tr(LocaleKeys.e_g_my_next_five_years),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
