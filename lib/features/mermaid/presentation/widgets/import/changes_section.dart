import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/card_list.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/import_notice.dart';
import '../../mermaid_texts.dart';

/// What was changed or left out to fit a tree.
class ChangesSection extends StatelessWidget {
  const ChangesSection({super.key, required this.notices});

  static const _mostListed = 30;

  final List<ImportNotice> notices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;
    final unlisted = notices.length - _mostListed;
    final lines = [
      for (final notice in notices.take(_mostListed))
        context.importNotice(notice),
      if (unlisted > 0) context.counted(LocaleKeys.and_n_more, unlisted),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        SectionTitle(context.tr(LocaleKeys.changed_to_fit_a_tree)),
        CardList(
          children: [
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20, color: muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(line, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
