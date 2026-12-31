import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_styles.dart';

class LanguageOption extends StatelessWidget {
  const LanguageOption({
    super.key,
    required this.title,
    required this.isPicked,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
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
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.bodyStrong),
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
                if (isPicked) Icon(Icons.check_rounded, color: palette.link),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
