import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Notes that save themselves shortly after typing stops.
class NotesField extends StatefulWidget {
  const NotesField({super.key, required this.notes, required this.onChanged});

  final String notes;
  final ValueChanged<String> onChanged;

  @override
  State<NotesField> createState() => _NotesFieldState();
}

class _NotesFieldState extends State<NotesField> {
  late final _text = TextEditingController(text: widget.notes);
  Timer? _pause;

  void _save() {
    _pause?.cancel();
    _pause = null;
    widget.onChanged(_text.text);
  }

  @override
  void dispose() {
    // Leaving the screen must not lose what was just typed.
    if (_pause != null) _save();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      context.tr(LocaleKeys.notes),
      child: TextField(
        controller: _text,
        minLines: 3,
        maxLines: 10,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          _pause?.cancel();
          _pause = Timer(const Duration(milliseconds: 600), _save);
        },
        onTapOutside: (_) {
          FocusScope.of(context).unfocus();
          if (_pause != null) _save();
        },
        decoration: InputDecoration(
          hintText: context.tr(LocaleKeys.anything_worth_remembering),
        ),
      ),
    );
  }
}
