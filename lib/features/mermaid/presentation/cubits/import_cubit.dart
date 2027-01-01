import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../goals/data/models/goal_node.dart';
import '../../data/codec/mermaid_parser.dart';
import '../../data/datasources/mermaid_file_data_source.dart';
import '../../data/models/import_notice.dart';
import '../../data/models/mermaid_draft.dart';
import '../../data/models/mermaid_words.dart';
import 'import_problem.dart';
import 'import_state.dart';

final _extension = RegExp(r'\.\w+$');

/// Takes a chart from text to goals ready to be added.
class ImportCubit extends Cubit<ImportState> {
  ImportCubit(this._files, {this._now = DateTime.now})
    : super(const ImportEditing());

  final MermaidFileDataSource _files;
  final DateTime Function() _now;

  /// So that a second tap cannot add everything twice.
  var _isConfirmed = false;

  /// Reads a chart, wherever the text came from, and moves on to the review.
  void read(String text, {required MermaidWords words, String fileName = ''}) {
    if (text.trim().isEmpty) {
      emit(const ImportEditing(NothingToRead()));
      return;
    }
    if (utf8.encode(text).length > maxImportBytes) {
      emit(const ImportEditing(TextTooLarge()));
      return;
    }
    final draft = readMermaid(text, words: words, now: _now());
    if (draft.size > maxImportSteps) {
      emit(ImportEditing(TooManySteps(draft.size)));
      return;
    }
    if (draft.nodes.isEmpty) {
      final skipped = draft.notices.whereType<ChartSkipped>().firstOrNull;
      emit(
        ImportEditing(
          skipped == null
              ? const NoChartFound()
              : OnlyOtherCharts(skipped.kind),
        ),
      );
      return;
    }
    emit(
      ImportReviewing(
        draft: draft,
        text: text,
        fileName: fileName,
        name: draft.name.isNotEmpty
            ? draft.name
            : fileName.replaceFirst(_extension, ''),
      ),
    );
  }

  Future<void> chooseFile(MermaidWords words) async {
    try {
      final file = await _files.pick(maxBytes: maxImportBytes);
      if (isClosed || file == null) return;
      if (file.text case final text?) {
        read(text, words: words, fileName: file.name);
      } else {
        emit(const ImportEditing(TextTooLarge()));
      }
    } catch (error, stack) {
      addError(error, stack);
      if (!isClosed) emit(const ImportEditing(FileUnreadable()));
    }
  }

  void backToText() => emit(const ImportEditing());

  void chooseJoin(bool isJoinChosen) =>
      _review((review) => review.copyWith(isJoinChosen: isJoinChosen));

  void rename(String name) => _review((review) => review.copyWith(name: name));

  void toggleGoal(String id) => _review(
    (review) => review.copyWith(
      leftOut: review.leftOut.contains(id)
          ? review.leftOut.difference({id})
          : {...review.leftOut, id},
    ),
  );

  void toggleStep(String id) => _review((review) {
    final isDone = review.forest.node(id).progress == 100;
    return review.copyWith(marks: {...review.marks, id: isDone ? 0 : 100});
  });

  /// What to add, or null with what is wrong shown.
  ({List<GoalNode> nodes, String? joinAs})? confirm() {
    final review = state;
    if (review is! ImportReviewing || _isConfirmed) return null;
    if (review.chosenIds.isEmpty) {
      emit(review.copyWith(problem: const NoGoalChosen()));
      return null;
    }
    if (review.joins && review.name.trim().isEmpty) {
      emit(review.copyWith(problem: const BigGoalUnnamed()));
      return null;
    }
    _isConfirmed = true;
    return (
      nodes: review.chosenNodes,
      joinAs: review.joins ? review.name.trim() : null,
    );
  }

  void _review(ImportReviewing Function(ImportReviewing) change) {
    if (state case final ImportReviewing review) emit(change(review));
  }
}
