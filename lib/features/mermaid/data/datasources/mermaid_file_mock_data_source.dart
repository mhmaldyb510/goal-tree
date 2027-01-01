import 'dart:convert';

import 'mermaid_file_data_source.dart';

/// Keeps files in memory. Set [file] to what would be chosen, or [error] to
/// make every call fail.
class MermaidFileMockDataSource implements MermaidFileDataSource {
  MermaidFileMockDataSource({this.file, this.error});

  PickedTextFile? file;
  Object? error;

  /// While true, the person backs out of saving.
  var cancelsSave = false;

  final saved = <String, String>{};

  @override
  Future<PickedTextFile?> pick({required int maxBytes}) async {
    if (error case final failure?) throw failure;
    final chosen = file;
    final text = chosen?.text;
    if (text != null && utf8.encode(text).length > maxBytes) {
      return PickedTextFile(name: chosen!.name);
    }
    return chosen;
  }

  @override
  Future<bool> save({required String fileName, required String text}) async {
    if (error case final failure?) throw failure;
    if (cancelsSave) return false;
    saved[fileName] = text;
    return true;
  }
}
