import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_colors.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/utils/color_math.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/appearance_cubit.dart';
import 'color_dot.dart';
import 'own_color_panel.dart';

/// The six colors of the design, or the person's own.
class ColorPicker extends StatefulWidget {
  const ColorPicker({super.key, required this.color});

  final int color;

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  static const _names = [
    LocaleKeys.yellow,
    LocaleKeys.coral,
    LocaleKeys.pink,
    LocaleKeys.violet,
    LocaleKeys.blue,
    LocaleKeys.green,
  ];

  /// Null until a dot is tapped: then a color outside the six means own.
  bool? _own;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final listed = AppColors.swatches.indexOf(widget.color);
    final own = _own ?? listed < 0;
    final mode = theme.brightness == Brightness.dark
        ? PaletteMode.dark
        : PaletteMode.light;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr(LocaleKeys.color),
                style: theme.textTheme.bodyStrong,
              ),
            ),
            Text(
              context.tr(own ? LocaleKeys.your_own : _names[listed]),
              style: theme.textTheme.bodyMedium!.copyWith(color: palette.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final (index, swatch) in AppColors.swatches.indexed)
              ColorDot(
                label: context.tr(_names[index]),
                isPicked: !own && index == listed,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF000000 | swatch),
                ),
                mark: !own && index == listed
                    ? Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppPalette.fromSeed(swatch, mode).onFill,
                      )
                    : null,
                onTap: () {
                  setState(() => _own = false);
                  context.read<AppearanceCubit>().paint(swatch);
                },
              ),
            ColorDot(
              label: context.tr(LocaleKeys.choose_your_own_color),
              isPicked: own,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    for (var hue = 0; hue <= 360; hue += 60)
                      Color(
                        0xFF000000 |
                            fromOklch((l: 0.72, c: 0.17, h: hue.toDouble())),
                      ),
                  ],
                ),
              ),
              onTap: () => setState(() => _own = true),
            ),
          ],
        ),
        if (own) OwnColorPanel(color: widget.color),
      ],
    );
  }
}
