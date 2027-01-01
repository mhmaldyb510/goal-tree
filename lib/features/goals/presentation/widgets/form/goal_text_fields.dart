import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_node.dart';

/// Title, reason and description.
class GoalTextFields extends StatelessWidget {
  const GoalTextFields({
    super.key,
    required this.title,
    required this.why,
    required this.description,
    required this.isGoal,
    required this.titleError,
    required this.onTitleChanged,
  });

  final TextEditingController title;
  final TextEditingController why;
  final TextEditingController description;
  final bool isGoal;
  final String? titleError;
  final ValueChanged<String> onTitleChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(
          context.tr(LocaleKeys.title),
          child: TextField(
            controller: title,
            onChanged: onTitleChanged,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            // So that an export always comes back whole.
            inputFormatters: [LengthLimitingTextInputFormatter(maxTitleLength)],
            decoration: InputDecoration(
              errorText: titleError,
              hintText: context.tr(
                isGoal
                    ? LocaleKeys.e_g_move_to_the_usa
                    : LocaleKeys.e_g_practice_speaking_every_day,
              ),
            ),
          ),
        ),
        if (isGoal) ...[
          const SizedBox(height: 16),
          FieldLabel(
            context.tr(LocaleKeys.why_does_this_matter_to_you),
            child: TextField(
              controller: why,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: context.tr(LocaleKeys.so_that_i_can),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(LocaleKeys.this_stays_at_the_top_of_your_tree_and_i),
            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          ),
        ],
        const SizedBox(height: 16),
        FieldLabel(
          context.tr(LocaleKeys.description),
          note: context.tr(LocaleKeys.optional),
          child: TextField(
            controller: description,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: context.tr(LocaleKeys.what_does_done_look_like),
            ),
          ),
        ),
      ],
    );
  }
}
