import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../utils/app_styles.dart';

/// A label above a form field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.note, required this.child});

  final String label;

  /// Shown after the label, such as "(optional)".
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text.rich(
            TextSpan(
              text: label,
              style: theme.textTheme.labelMedium,
              children: [
                if (note != null)
                  TextSpan(
                    text: ' $note',
                    style: theme.textTheme.labelNote.copyWith(color: muted),
                  ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
