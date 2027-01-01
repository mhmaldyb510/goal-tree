import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import 'mermaid_file_data_source.dart';

/// Through the system's own file screens.
class MermaidFilePickerDataSource implements MermaidFileDataSource {
  @override
  Future<PickedTextFile?> pick({required int maxBytes}) async {
    // Any type, as Android knows none for `.mmd` and would grey it out.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final length = await file.length();
    if (length != null && length > maxBytes) {
      return PickedTextFile(name: file.name);
    }
    final bytes = await file.readAsBytes();
    return PickedTextFile(
      name: file.name,
      text: bytes.length > maxBytes
          ? null
          : utf8.decode(bytes, allowMalformed: true),
    );
  }

  @override
  Future<bool> save({required String fileName, required String text}) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(text),
    );
    return saved != null;
  }
}
