/// Words the reader writes into what it makes, in the person's language.
class MermaidWords {
  const MermaidWords({required this.group, required this.alsoPartOf});

  /// The title of a subgraph without one.
  final String group;

  /// The note on a step that sat under more than one goal.
  final String Function(List<String> goals) alsoPartOf;
}
