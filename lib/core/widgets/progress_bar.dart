import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'slant_clipper.dart';

/// How far along a branch is, from 0 to 100.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    final direction = Directionality.of(context);

    return ColoredBox(
      color: palette.sheet,
      child: SizedBox(
        height: 14,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 250),
          alignment: AlignmentDirectional.centerStart,
          widthFactor: percent / 100,
          child: ClipPath(
            clipper: SlantClipper(direction, slant: 9),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart.resolve(direction),
                  end: AlignmentDirectional.centerEnd.resolve(direction),
                  colors: [palette.fill, palette.press],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
