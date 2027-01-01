import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_formats.dart';
import '../../../../generated/locale_keys.g.dart';

/// The time of day a goal is reminded of.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  final int hour;
  final int minute;
  final ValueChanged<TimeOfDay> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Semantics(
      button: true,
      label: context.tr(LocaleKeys.time),
      child: Material(
        color: palette.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pick(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.time(hour, minute),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.schedule_rounded, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
