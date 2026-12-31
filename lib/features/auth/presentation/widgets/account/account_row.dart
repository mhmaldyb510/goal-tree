import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_styles.dart';

/// One tappable line of the account card: what it is, and what tapping does.
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.title,
    required this.action,
    required this.onTap,
    this.note,
  });

  final String title;
  final String action;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyStrong),
                  if (note != null)
                    Text(
                      note!,
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: palette.ok,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                action,
                textAlign: TextAlign.end,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: palette.link,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
