import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../generated/locale_keys.g.dart';
import 'sign_in_art_painter.dart';
import 'sign_in_top_bar.dart';

/// The logo, the drawing and the headline above the form.
class SignInIntro extends StatelessWidget {
  const SignInIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SignInTopBar(),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: AspectRatio(
            aspectRatio: 342 / 206,
            child: CustomPaint(
              painter: SignInArtPainter(theme.extension<AppPalette>()!),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(
            context.tr(LocaleKeys.big_goals_grow_one_step_at_a_time),
            style: theme.textTheme.headlineMedium,
          ),
        ),
      ],
    );
  }
}
