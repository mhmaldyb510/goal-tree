import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_styles.dart';
import '../../../../../core/widgets/bottom_bar.dart';
import '../../../../../core/widgets/page_scaffold.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../../../../core/widgets/screen_header.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../cubits/import_cubit.dart';
import '../../cubits/import_problem.dart';
import '../../mermaid_texts.dart';
import 'problem_line.dart';

/// Where a file is chosen or its text pasted.
class ImportTextView extends StatelessWidget {
  const ImportTextView({
    super.key,
    required this.controller,
    required this.problem,
  });

  final TextEditingController controller;
  final ImportProblem? problem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;
    final import = context.read<ImportCubit>();

    return PageScaffold(
      header: ScreenHeader(
        title: context.tr(LocaleKeys.import_a_tree),
        trailing: RoundIconButton(
          icon: Icons.close_rounded,
          label: context.tr(LocaleKeys.cancel),
          onPressed: context.pop,
        ),
      ),
      bottomBar: BottomBar(
        child: FilledButton(
          onPressed: () =>
              import.read(controller.text, words: context.mermaidWords),
          child: Text(context.tr(LocaleKeys.review)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            context.tr(LocaleKeys.flowcharts_and_mind_maps_from_a_mermaid),
            style: theme.textTheme.bodyLarge!.copyWith(color: muted),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => import.chooseFile(context.mermaidWords),
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(context.tr(LocaleKeys.choose_a_mmd_file)),
          ),
          if (problem case final problem?) ...[
            const SizedBox(height: 12),
            ProblemLine(context.importProblem(problem)),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(LocaleKeys.or_paste_it_here),
                  style: theme.textTheme.bodyStrong,
                ),
              ),
              TextButton(
                onPressed: () => controller.text = context.mermaidExample,
                child: Text(context.tr(LocaleKeys.use_an_example)),
              ),
            ],
          ),
          TextField(
            controller: controller,
            minLines: 9,
            maxLines: 14,
            keyboardType: TextInputType.multiline,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            style: theme.textTheme.code,
            decoration: InputDecoration(
              hintText: context.mermaidHint,
              hintTextDirection: TextDirection.ltr,
              hintStyle: theme.textTheme.code.copyWith(color: muted),
              hintMaxLines: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(LocaleKeys.youll_check_goals_and_progress_before_an),
            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
