import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/tree_layout/tree_layout.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/switch_row.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import '../../../goals/presentation/cubits/goals_state.dart';
import '../../../settings/presentation/cubits/appearance_cubit.dart';
import '../../data/codec/mermaid_writer.dart';
import '../mermaid_file_name.dart';
import '../widgets/export/export_actions.dart';
import '../widgets/export/export_preview.dart';

/// Goals as Mermaid text, to copy or save.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, this.goalId});

  /// The goal picked to begin with, or null for all of them.
  final String? goalId;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  static const _all = '';

  late var _picked = widget.goalId ?? _all;
  var _withDetails = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppPalette>()!.muted;
    final state = context.watch<GoalsCubit>().state;
    final forest = state is GoalsLoaded ? state.forest : null;
    final goals = forest?.goals ?? const [];
    final picked = goals.any((goal) => goal.id == _picked) ? _picked : _all;
    final appearance = context.watch<AppearanceCubit>().state;

    var text = '';
    var fileName = '';
    if (forest != null && goals.isNotEmpty) {
      text = writeMermaid(
        forest,
        picked == _all ? [for (final goal in goals) goal.id] : [picked],
        withDetails: _withDetails,
        across: appearance.treeDirection == TreeDirection.across,
        colors: _colors(appearance.color),
      );
      fileName = mermaidFileName(
        picked == _all
            ? context.tr(LocaleKeys.my_goals)
            : forest.node(picked).title,
      );
    }

    return PageScaffold(
      header: ScreenHeader(
        leading: RoundIconButton(
          icon: Icons.arrow_back_rounded,
          label: context.tr(LocaleKeys.back),
          onPressed: context.pop,
        ),
        title: context.tr(LocaleKeys.k_export),
      ),
      bottomBar: ExportActions(text: text, fileName: fileName),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            context.tr(LocaleKeys.a_mermaid_file_opens_in_github_notion_ob),
            style: theme.textTheme.bodyLarge!.copyWith(color: muted),
          ),
          const SizedBox(height: 16),
          FieldLabel(
            context.tr(LocaleKeys.what_to_export),
            child: DropdownButtonFormField<String>(
              initialValue: picked,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: _all,
                  child: Text(context.tr(LocaleKeys.all_goals_in_one_file)),
                ),
                for (final goal in goals)
                  DropdownMenuItem(
                    value: goal.id,
                    child: Text(goal.title, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => setState(() => _picked = id ?? _all),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: SwitchRow(
              title: context.tr(LocaleKeys.keep_progress_and_details),
              subtitle: context.tr(
                _withDetails
                    ? LocaleKeys.tasks_dates_notes_and_links_come_back_on
                    : LocaleKeys.only_the_boxes_and_lines,
              ),
              value: _withDetails,
              onChanged: (value) => setState(() => _withDetails = value),
            ),
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 16),
            ExportPreview(text: text),
          ],
        ],
      ),
    );
  }

  /// The chosen color as it looks on paper, whatever the theme now.
  MermaidColors _colors(int seed) {
    final look = AppPalette.fromSeed(seed, PaletteMode.light);
    int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
    return MermaidColors(
      fill: rgb(look.fill),
      rim: rgb(look.rim),
      onFill: rgb(look.onFill),
      link: rgb(look.link),
      ink: rgb(look.ink),
      warn: rgb(look.warn),
      warnEdge: rgb(look.warnEdge),
      navy: rgb(look.navy),
    );
  }
}
