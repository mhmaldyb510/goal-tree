import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../utils/app_formats.dart';

/// Picks a calendar date, or clears it. Dates are midnight UTC.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.placeholder,
    required this.onChanged,
  });

  final DateTime? value;
  final String placeholder;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final current = value;
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null
          ? DateTime.now()
          : DateTime(current.year, current.month, current.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final date = value;

    return Material(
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
            padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    date == null ? placeholder : context.date(date, full: true),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: date == null ? palette.muted : palette.ink,
                    ),
                  ),
                ),
                if (date != null)
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    onPressed: () => onChanged(null),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.calendar_today_outlined, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
