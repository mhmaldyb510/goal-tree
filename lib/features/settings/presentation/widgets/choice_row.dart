import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/segmented_choice.dart';

/// A named setting with its few options side by side.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: FieldLabel(
        title,
        child: SegmentedChoice<T>(
          options: options,
          selected: selected,
          onSelected: onSelected,
        ),
      ),
    );
  }
}
