import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'slant_clipper.dart';

class AppTabBarItem extends StatelessWidget {
  const AppTabBarItem({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: isSelected ? 1 : 0,
                child: ClipPath(
                  clipper: SlantClipper(Directionality.of(context), slant: 4),
                  child: ColoredBox(
                    color: palette.link,
                    child: const SizedBox(width: 36, height: 5),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: isSelected ? palette.link : palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
