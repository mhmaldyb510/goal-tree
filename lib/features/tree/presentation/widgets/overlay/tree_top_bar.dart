import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../../../../generated/locale_keys.g.dart';
import 'quiet_pill.dart';

/// Back to the goals, and a way to the branches that have gone quiet.
class TreeTopBar extends StatelessWidget {
  const TreeTopBar({
    super.key,
    required this.quietCount,
    required this.onShowQuiet,
  });

  final int quietCount;
  final VoidCallback onShowQuiet;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RoundIconButton(
              icon: Icons.arrow_back_rounded,
              label: context.tr(LocaleKeys.back_to_goals),
              onPressed: () => context.go(AppRoutes.goals),
            ),
            if (quietCount > 0)
              QuietPill(count: quietCount, onTap: onShowQuiet),
          ],
        ),
      ),
    );
  }
}
