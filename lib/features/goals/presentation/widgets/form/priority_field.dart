import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../core/widgets/segmented_choice.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_node.dart';

class PriorityField extends StatelessWidget {
  const PriorityField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final NodePriority value;
  final ValueChanged<NodePriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      context.tr(LocaleKeys.priority),
      child: SegmentedChoice<NodePriority>(
        options: {
          NodePriority.low: context.tr(LocaleKeys.low),
          NodePriority.medium: context.tr(LocaleKeys.medium),
          NodePriority.high: context.tr(LocaleKeys.high),
        },
        selected: value,
        onSelected: onChanged,
      ),
    );
  }
}
