import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/card_list.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../generated/locale_keys.g.dart';
import 'settings_row.dart';

class MermaidSection extends StatelessWidget {
  const MermaidSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.tr(LocaleKeys.mermaid_files)),
        CardList(
          children: [
            SettingsRow(
              title: context.tr(LocaleKeys.import_a_mmd_file),
              onTap: () => context.push(AppRoutes.import),
            ),
            SettingsRow(
              title: context.tr(LocaleKeys.export_my_goals),
              onTap: () => context.push(AppRoutes.export()),
            ),
          ],
        ),
      ],
    );
  }
}
