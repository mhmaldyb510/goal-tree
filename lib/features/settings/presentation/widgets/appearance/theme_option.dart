import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_styles.dart';
import 'theme_preview_painter.dart';

class ThemeOption extends StatelessWidget {
  const ThemeOption({
    super.key,
    required this.title,
    required this.preview,
    required this.isPicked,
    required this.onTap,
  });

  final String title;
  final ThemePreviewPainter preview;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Semantics(
      button: true,
      selected: isPicked,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPicked ? palette.link : palette.border,
                  width: isPicked ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 106 / 84,
                  child: CustomPaint(painter: preview),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.choice),
          ],
        ),
      ),
    );
  }
}
