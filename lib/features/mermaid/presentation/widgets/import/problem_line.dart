import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';

/// Why the import cannot go on, read out as it appears.
class ProblemLine extends StatelessWidget {
  const ProblemLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.extension<AppPalette>()!.err;

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(color: error),
            ),
          ),
        ],
      ),
    );
  }
}
