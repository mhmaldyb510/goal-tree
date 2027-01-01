import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../core/utils/app_formats.dart';
import '../../../generated/locale_keys.g.dart';
import '../data/models/import_notice.dart';
import '../data/models/mermaid_words.dart';
import 'cubits/import_problem.dart';

/// The sentences of importing, and the example chart.
extension MermaidTexts on BuildContext {
  MermaidWords get mermaidWords => MermaidWords(
    group: tr(LocaleKeys.group),
    alsoPartOf: (goals) => tr(
      LocaleKeys.also_part_of_list,
      namedArgs: {
        'list': goals.map((goal) => '“$goal”').join(tr(LocaleKeys.and)),
      },
    ),
  );

  String importProblem(ImportProblem problem) => switch (problem) {
    NothingToRead() => tr(LocaleKeys.paste_some_mermaid_text_or_choose_a_file),
    TextTooLarge() => tr(LocaleKeys.that_file_is_too_large_the_most_goaltree),
    FileUnreadable() => tr(LocaleKeys.that_file_could_not_be_opened_try_pastin),
    NoChartFound() => tr(LocaleKeys.no_chart_found_the_text_should_start_wit),
    OnlyOtherCharts(:final kind) => _skipped(kind),
    TooManySteps(:final count) => counted(
      LocaleKeys.this_file_has_n_steps_the_most_goaltree,
      count,
    ),
    NoGoalChosen() => tr(LocaleKeys.choose_at_least_one_goal_to_import),
    BigGoalUnnamed() => tr(LocaleKeys.give_the_big_goal_a_name_first),
  };

  String importNotice(ImportNotice notice) => switch (notice) {
    SelfLinkDropped(:final title) => tr(
      LocaleKeys.a_pointed_to_itself_that_line_was_droppe,
      namedArgs: {'a': title},
    ),
    LoopDropped(:final from, :final to) => tr(
      LocaleKeys.a_led_back_up_to_b_that_line_was_dropped,
      namedArgs: {'a': from, 'b': to},
    ),
    SecondParentNoted(:final title, :final keptUnder, :final other) => tr(
      LocaleKeys.b_sat_under_two_goals_it_stays_under_c_w,
      namedArgs: {'a': other, 'b': title, 'c': keptUnder},
    ),
    FinishedGoalStillOpen(:final title) => tr(
      LocaleKeys.a_was_marked_done_but_still_has_open_ste,
      namedArgs: {'a': title},
    ),
    ChartSkipped(:final kind) => _skipped(kind),
    LinesSkipped(:final count) => counted(
      LocaleKeys.n_lines_could_not_be_read_and_were_skipp,
      count,
    ),
  };

  String _skipped(String kind) => tr(
    LocaleKeys.skipped_k_only_flowcharts_and_mind_maps,
    namedArgs: {
      'k': switch (kind) {
        'sequenceDiagram' => tr(LocaleKeys.sequence_diagram),
        'gantt' => tr(LocaleKeys.gantt_chart),
        'classDiagram' => tr(LocaleKeys.class_diagram),
        'stateDiagram' => tr(LocaleKeys.state_diagram),
        'erDiagram' => tr(LocaleKeys.database_diagram),
        'pie' => tr(LocaleKeys.pie_chart),
        'timeline' => tr(LocaleKeys.timeline),
        'gitGraph' => tr(LocaleKeys.git_graph),
        _ => tr(LocaleKeys.k_chart, namedArgs: {'k': kind}),
      },
    },
  );

  String get mermaidHint => [
    'graph TD',
    '  A[${tr(LocaleKeys.big_goal)}] --> B[${tr(LocaleKeys.sub_goal)}]',
    '  B --> C[${tr(LocaleKeys.first_step)}]:::done',
  ].join('\n');

  /// Two plans, as the design shows them.
  String get mermaidExample => [
    'graph TD',
    '  A[${tr(LocaleKeys.open_my_own_bakery)}] --> '
        'B[${tr(LocaleKeys.learn_the_craft)}]',
    '  A --> C[${tr(LocaleKeys.find_a_place)}]',
    '  A --> M[${tr(LocaleKeys.save_for_the_first_year)}]',
    '  B --> D[${tr(LocaleKeys.finish_a_pastry_course)}]:::done',
    '  B --> E["${tr(LocaleKeys.sell_at_a_weekly_market)} (50%)"]',
    '  C --> F[${tr(LocaleKeys.compare_three_locations)}]',
    '  C --> G[${tr(LocaleKeys.sign_the_lease)}]',
    '  M --> G',
    '  M --> H[${tr(LocaleKeys.put_aside_money_each_month)}]',
    '',
    'graph TD',
    '  A[${tr(LocaleKeys.learn_to_swim)}] --> '
        'B["[x] ${tr(LocaleKeys.join_a_beginner_class)}"]',
    '  A --> C["[ ] ${tr(LocaleKeys.swim_50_metres_without_stopping)}"]',
  ].join('\n');
}
