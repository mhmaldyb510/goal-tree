import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/widgets/field_label.dart';

/// A slider whose track shows the colors it moves through.
class GradientSlider extends StatelessWidget {
  const GradientSlider({
    super.key,
    required this.title,
    required this.colors,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final List<Color> colors;
  final double value, min, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    const clear = Color(AppColors.transparent);

    return FieldLabel(
      title,
      // Hue and lightness run the same way in every language.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 12,
              right: 12,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: palette.border),
                  gradient: LinearGradient(colors: colors),
                ),
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: clear,
                inactiveTrackColor: clear,
                thumbColor: palette.ink,
              ),
              child: Semantics(
                label: title,
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
