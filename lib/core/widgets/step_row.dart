import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'step_checkbox.dart';

/// A step with its own tick box. Tapping the text opens it.
class StepRow extends StatelessWidget {
  const StepRow({
    super.key,
    required this.title,
    required this.percent,
    required this.isDone,
    required this.toggleLabel,
    required this.onToggle,
    required this.onOpen,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final int percent;
  final bool isDone;
  final String toggleLabel;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        children: [
          Semantics(
            button: true,
            checked: isDone,
            label: toggleLabel,
            child: InkWell(
              onTap: onToggle,
              child: SizedBox(
                width: 54,
                height: 60,
                child: Center(
                  child: StepCheckbox(percent: percent, isDone: isDone),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 16, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: isDone ? palette.muted : palette.ink,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: palette.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
