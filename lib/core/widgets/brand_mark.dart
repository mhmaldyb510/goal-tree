import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'brand_mark_painter.dart';

/// The GoalTree logo on its tile.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: CustomPaint(
          size: Size.square(size * 0.75),
          painter: BrandMarkPainter(palette.onFill),
        ),
      ),
    );
  }
}
