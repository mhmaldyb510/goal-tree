import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';

/// One color to pick, with a ring around the picked one.
class ColorDot extends StatelessWidget {
  const ColorDot({
    super.key,
    required this.label,
    required this.decoration,
    required this.isPicked,
    required this.onTap,
    this.mark,
  });

  final String label;
  final BoxDecoration decoration;
  final bool isPicked;
  final VoidCallback onTap;

  /// Drawn inside the dot.
  final Widget? mark;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;

    return Semantics(
      button: true,
      selected: isPicked,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isPicked ? palette.link : palette.border,
                  width: isPicked ? 3 : 1,
                ),
              ),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: decoration,
                child: mark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
