import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

/// A box that fills with progress and shows a tick once done.
class StepCheckbox extends StatelessWidget {
  const StepCheckbox({
    super.key,
    required this.percent,
    required this.isDone,
    this.size = 24,
  });

  final int percent;
  final bool isDone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(7),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: isDone ? palette.fill : palette.border,
          width: 2,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: isDone ? 1 : percent / 100,
              heightFactor: 1,
              child: ColoredBox(color: palette.fill),
            ),
          ),
          if (isDone)
            Icon(Icons.check_rounded, size: size - 6, color: palette.onFill),
        ],
      ),
    );
  }
}
