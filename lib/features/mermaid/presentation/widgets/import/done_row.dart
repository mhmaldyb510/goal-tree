import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_formats.dart';
import '../../../../../core/widgets/step_checkbox.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/import_cubit.dart';

class DoneRow extends StatelessWidget {
  const DoneRow({
    super.key,
    required this.id,
    required this.title,
    required this.percent,
  });

  final String id;
  final String title;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;
    final isDone = percent == 100;

    return MergeSemantics(
      child: Semantics(
        checked: isDone,
        child: InkWell(
          onTap: () => context.read<ImportCubit>().toggleStep(id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  StepCheckbox(percent: percent, isDone: isDone),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: isDone ? palette.muted : palette.ink,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (percent > 0) ...[
                    const SizedBox(width: 12),
                    Text(
                      isDone
                          ? context.tr(LocaleKeys.done)
                          : context.percent(percent),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
