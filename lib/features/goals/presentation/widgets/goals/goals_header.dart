import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/brand_mark.dart';
import '../../../../../core/widgets/screen_header.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../settings/presentation/widgets/theme_toggle_button.dart';

class GoalsHeader extends StatelessWidget {
  const GoalsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenHeader(
      title: context.tr(LocaleKeys.goals),
      leading: const BrandMark(),
      trailing: const ThemeToggleButton(),
    );
  }
}
