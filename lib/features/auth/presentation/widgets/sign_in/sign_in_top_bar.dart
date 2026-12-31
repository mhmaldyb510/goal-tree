import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/brand_mark.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../../settings/presentation/language_texts.dart';

/// The logo, and the way to change language before signing in.
class SignInTopBar extends StatelessWidget {
  const SignInTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 36),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            context.tr(LocaleKeys.app_name),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.language),
          icon: const Icon(Icons.language_rounded, size: 20),
          label: Text(context.languageName(context.locale.languageCode)),
        ),
      ],
    );
  }
}
