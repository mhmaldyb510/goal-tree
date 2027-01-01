/// Why an import cannot go on.
sealed class ImportProblem {
  const ImportProblem();
}

final class NothingToRead extends ImportProblem {
  const NothingToRead();
}

final class TextTooLarge extends ImportProblem {
  const TextTooLarge();
}

final class FileUnreadable extends ImportProblem {
  const FileUnreadable();
}

final class NoChartFound extends ImportProblem {
  const NoChartFound();
}

/// Only charts that have no tree, the first of them of this [kind].
final class OnlyOtherCharts extends ImportProblem {
  const OnlyOtherCharts(this.kind);

  final String kind;
}

final class TooManySteps extends ImportProblem {
  const TooManySteps(this.count);

  final int count;
}

final class NoGoalChosen extends ImportProblem {
  const NoGoalChosen();
}

final class BigGoalUnnamed extends ImportProblem {
  const BigGoalUnnamed();
}
