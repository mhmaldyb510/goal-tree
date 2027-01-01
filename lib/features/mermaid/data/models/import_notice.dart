/// Something that was changed, or left out, to fit a tree.
sealed class ImportNotice {
  const ImportNotice();
}

final class SelfLinkDropped extends ImportNotice {
  const SelfLinkDropped(this.title);

  final String title;
}

final class LoopDropped extends ImportNotice {
  const LoopDropped({required this.from, required this.to});

  final String from;
  final String to;
}

/// A step with two parents stays under the first and gets a note.
final class SecondParentNoted extends ImportNotice {
  const SecondParentNoted({
    required this.title,
    required this.keptUnder,
    required this.other,
  });

  final String title;
  final String keptUnder;
  final String other;
}

final class FinishedGoalStillOpen extends ImportNotice {
  const FinishedGoalStillOpen(this.title);

  final String title;
}

/// A chart of a kind that has no tree, such as a sequence diagram.
final class ChartSkipped extends ImportNotice {
  const ChartSkipped(this.kind);

  /// The word the chart starts with.
  final String kind;
}

final class LinesSkipped extends ImportNotice {
  const LinesSkipped(this.count);

  final int count;
}
