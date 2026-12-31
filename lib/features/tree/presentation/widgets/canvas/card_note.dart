import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';

/// The second line of a card: progress on a goal, quiet time on a branch.
class CardNote extends StatelessWidget {
  const CardNote({
    super.key,
    required this.text,
    required this.color,
    required this.isWarning,
  });

  final String text;
  final Color color;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = isWarning ? textTheme.cardWarning : textTheme.cardNote;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isWarning) ...[
            Icon(Icons.warning_amber_rounded, size: 14, color: color),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(text, style: style.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
