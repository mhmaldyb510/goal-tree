import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

class AppMessageContent extends StatelessWidget {
  const AppMessageContent({
    super.key,
    required this.text,
    required this.isSuccess,
  });

  final String text;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final color = isSuccess ? palette.ok : palette.ink;

    return Row(
      children: [
        if (isSuccess) ...[
          Icon(Icons.check_circle_outline, size: 18, color: color),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.labelMedium!.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
