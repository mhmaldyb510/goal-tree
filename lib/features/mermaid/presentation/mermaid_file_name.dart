final _between = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);
final _outerDashes = RegExp(r'^-+|-+$');

/// A title as a file name, such as `open-my-own-bakery.mmd`.
String mermaidFileName(String title) {
  final dashed = title
      .toLowerCase()
      .replaceAll(_between, '-')
      .replaceAll(_outerDashes, '');
  // By characters, so that none is cut in half.
  final name = String.fromCharCodes(dashed.runes.take(60));
  return '${name.isEmpty ? 'goals' : name}.mmd';
}
