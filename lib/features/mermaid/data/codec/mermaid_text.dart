import 'dart:math';

import '../../../goals/data/models/goal_node.dart';

final _breaks = RegExp(r'<br\s*/?>', caseSensitive: false);
final _tags = RegExp(r'</?[a-z][^>]*>', caseSensitive: false);
final _entities = RegExp(r'[#&]#?(\w+);');
final _digits = RegExp(r'^\d+$');
const _named = {
  'quot': '"',
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'nbsp': ' ',
  'apos': "'",
};

/// Text without tags and with entities decoded.
String plainText(String text) => text
    .replaceAll(_breaks, ' ')
    .replaceAll(_tags, '')
    .replaceAllMapped(_entities, (match) {
      final key = match[1]!;
      if (_named[key] case final value?) return value;
      final code = _digits.hasMatch(key) ? int.tryParse(key) : null;
      // Half a character, or none at all, would break the text it is put in.
      final isCharacter =
          code != null &&
          code > 0 &&
          code <= 0x10FFFF &&
          (code < 0xD800 || code > 0xDFFF);
      return isCharacter ? String.fromCharCode(code) : match[0]!;
    });

final _codeMarks = RegExp(r'^`|`$');
final _spaces = RegExp(r'\s+');
final _doneMark = RegExp(
  r'(?:\[\s*([xX✓✔]?)\s*\]|([✓✔✅☑])|([☐⬜]))\uFE0F?\s*(?=\S)',
);
final _share = RegExp(r'\s*(?:\((\d{1,3})\s*%\)|[:,–-]\s*(\d{1,3})\s*%)$');

/// A label as a title, and the progress it mentions, as in `[x] Read` or
/// `Save (40%)`.
({String title, int? progress}) readTitle(String label) {
  var title = label
      .replaceAll(_breaks, ' ')
      .trim()
      .replaceAll(_codeMarks, '')
      .replaceAll('**', '')
      .replaceAll(_spaces, ' ')
      .trim();
  int? progress;
  if (_doneMark.matchAsPrefix(title) case final mark?) {
    progress = (mark[1]?.isNotEmpty ?? false) || mark[2] != null ? 100 : 0;
    title = title.substring(mark.end);
  }
  final share = _share.firstMatch(title);
  if (share != null && share.start > 0) {
    progress = min(100, int.parse(share[1] ?? share[2]!));
    title = title.substring(0, share.start);
  }
  title = plainText(title).replaceAll(_spaces, ' ').trim();
  return (title: _shortened(title), progress: progress);
}

String _shortened(String title) {
  if (title.length <= maxTitleLength) return title;
  var end = maxTitleLength;
  // Not between the two halves of one character.
  if (title.codeUnitAt(end - 1) & 0xFC00 == 0xD800) end--;
  return title.substring(0, end).trimRight();
}

final _done = RegExp(
  r'^(done|complete|completed|finished|closed)$',
  caseSensitive: false,
);
final _active = RegExp(
  r'^(active|doing|wip|in-?progress|started)$',
  caseSensitive: false,
);
final _open = RegExp(
  r'^(todo|to-do|open|pending|notstarted)$',
  caseSensitive: false,
);

/// The progress a class name such as `:::done` stands for, if any.
int? classProgress(String name) {
  if (_done.hasMatch(name)) return 100;
  if (_active.hasMatch(name)) return 50;
  return _open.hasMatch(name) ? 0 : null;
}
