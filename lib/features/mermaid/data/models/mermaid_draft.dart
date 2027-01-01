import '../../../goals/data/models/goal_node.dart';
import 'import_notice.dart';

/// The most one import takes.
const maxImportBytes = 500000;
const maxImportSteps = 400;

/// What was read from a Mermaid file, before anything is added.
class MermaidDraft {
  const MermaidDraft({
    required this.size,
    this.nodes = const [],
    this.rootIds = const [],
    this.name = '',
    this.chartCount = 0,
    this.markedCount = 0,
    this.notices = const [],
  });

  /// Goals and steps under temporary ids, parents before their steps. Empty
  /// when there are more than [maxImportSteps].
  final List<GoalNode> nodes;
  final List<String> rootIds;

  /// How many goals and steps the text holds.
  final int size;

  /// The title the file gives itself, if any.
  final String name;

  /// Charts read, each under its own header.
  final int chartCount;

  /// Goals and steps the file says something about progress for.
  final int markedCount;

  /// What was changed to fit a tree.
  final List<ImportNotice> notices;
}
