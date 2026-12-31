import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/step_checkbox.dart';
import '../../../../../generated/locale_keys.g.dart';

/// The tick box that sits on a card's edge.
class CardCheckButton extends StatelessWidget {
  const CardCheckButton({
    super.key,
    required this.title,
    required this.percent,
    required this.isDone,
    required this.onTap,
  });

  final String title;
  final int percent;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: isDone,
      label: context.tr(
        isDone
            ? LocaleKeys.mark_title_as_not_done
            : LocaleKeys.mark_title_as_done,
        namedArgs: {'title': title},
      ),
      child: InkResponse(
        onTap: onTap,
        child: Center(
          child: StepCheckbox(percent: percent, isDone: isDone, size: 28),
        ),
      ),
    );
  }
}
