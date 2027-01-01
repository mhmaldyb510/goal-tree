import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/data/models/node_reminder.dart';
import '../reminder_words.dart';

/// How often a goal is reminded of.
class FrequencyField extends StatelessWidget {
  const FrequencyField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ReminderFrequency value;
  final ValueChanged<ReminderFrequency> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Semantics(
      label: context.tr(LocaleKeys.how_often),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
        decoration: BoxDecoration(
          color: palette.sheet,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.border, width: 1.5),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<ReminderFrequency>(
            value: value,
            isExpanded: true,
            dropdownColor: palette.surface,
            style: theme.textTheme.bodyLarge!.copyWith(color: palette.ink),
            items: [
              for (final frequency in ReminderFrequency.values)
                DropdownMenuItem(
                  value: frequency,
                  child: Text(context.frequencyName(frequency)),
                ),
            ],
            onChanged: (picked) {
              if (picked != null) onChanged(picked);
            },
          ),
        ),
      ),
    );
  }
}
