import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/locale_keys.g.dart';

/// The text as it will be saved. Long lines scroll sideways.
class ExportPreview extends StatelessWidget {
  const ExportPreview({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr(LocaleKeys.mermaid_text),
      // Left to right in every language, as Mermaid is written.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AppCard(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: Text(
              text.trimRight(),
              softWrap: false,
              style: Theme.of(context).textTheme.code,
            ),
          ),
        ),
      ),
    );
  }
}
