/// A file the person chose. [text] is null when it is over the size limit.
class PickedTextFile {
  const PickedTextFile({required this.name, this.text});

  final String name;
  final String? text;
}

/// Opening and saving Mermaid files.
abstract interface class MermaidFileDataSource {
  /// Null if the person backs out.
  Future<PickedTextFile?> pick({required int maxBytes});

  /// False if the person backs out.
  Future<bool> save({required String fileName, required String text});
}
