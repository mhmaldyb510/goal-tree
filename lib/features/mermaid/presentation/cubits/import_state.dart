import '../../../goals/data/models/goal_forest.dart';
import '../../../goals/data/models/goal_node.dart';
import '../../data/models/mermaid_draft.dart';
import 'import_problem.dart';

sealed class ImportState {
  const ImportState();
}

/// The text is being chosen or pasted.
final class ImportEditing extends ImportState {
  const ImportEditing([this.problem]);

  final ImportProblem? problem;
}

/// What was read is being checked before it is added.
final class ImportReviewing extends ImportState {
  ImportReviewing({
    required this.draft,
    required this.text,
    required this.fileName,
    required this.name,
    this.isJoinChosen = false,
    this.leftOut = const {},
    this.marks = const {},
    this.problem,
  }) : forest = GoalForest([
         for (final node in draft.nodes)
           marks.containsKey(node.id)
               ? node.copyWith(progress: marks[node.id])
               : node,
       ], now: draft.nodes.first.lastActivityAt);

  final MermaidDraft draft;
  final String text;

  /// Empty for pasted text.
  final String fileName;

  /// The name of the big goal, when joining.
  final String name;
  final bool isJoinChosen;

  /// Goals not to be added.
  final Set<String> leftOut;

  /// Steps ticked or unticked here.
  final Map<String, int> marks;
  final ImportProblem? problem;

  /// The trees as they would be added.
  final GoalForest forest;

  List<String> get chosenIds => [
    for (final id in draft.rootIds)
      if (!leftOut.contains(id)) id,
  ];

  bool get hasManyGoals => draft.rootIds.length > 1;

  /// Whether the chosen goals go in as steps of one.
  bool get joins => isJoinChosen && chosenIds.length > 1;

  List<GoalNode> get chosenNodes => [
    for (final id in chosenIds) ...forest.branchOf(id),
  ];

  /// A [problem] lasts until the next change.
  ImportReviewing copyWith({
    String? name,
    bool? isJoinChosen,
    Set<String>? leftOut,
    Map<String, int>? marks,
    ImportProblem? problem,
  }) => ImportReviewing(
    draft: draft,
    text: text,
    fileName: fileName,
    name: name ?? this.name,
    isJoinChosen: isJoinChosen ?? this.isJoinChosen,
    leftOut: leftOut ?? this.leftOut,
    marks: marks ?? this.marks,
    problem: problem,
  );
}
