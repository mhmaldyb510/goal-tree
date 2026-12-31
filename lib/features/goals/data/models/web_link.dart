import 'node_link.dart';

/// Turns typed text into a link, adding `https://` if it has no web scheme.
NodeLink? webLink(String text) {
  final raw = text.trim();
  if (raw.isEmpty) return null;
  final hasScheme = RegExp(r'^https?://', caseSensitive: false).hasMatch(raw);
  final url = hasScheme ? raw : 'https://$raw';
  final label = url.replaceFirst(
    RegExp(r'^https?://(www\.)?', caseSensitive: false),
    '',
  );
  return NodeLink(label: label, url: url);
}
