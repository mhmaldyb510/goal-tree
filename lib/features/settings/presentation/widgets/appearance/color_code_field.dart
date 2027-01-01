import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';

/// A color typed as a code, such as #2563EB.
class ColorCodeField extends StatelessWidget {
  const ColorCodeField({
    super.key,
    required this.controller,
    required this.isBad,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool isBad;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      context.tr(LocaleKeys.color_code),
      child: TextField(
        controller: controller,
        textDirection: TextDirection.ltr,
        autocorrect: false,
        enableSuggestions: false,
        maxLength: 9,
        onChanged: onChanged,
        decoration: InputDecoration(
          counterText: '',
          errorText: isBad
              ? context.tr(LocaleKeys.use_a_code_like_2563eb)
              : null,
        ),
      ),
    );
  }
}
