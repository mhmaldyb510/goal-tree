import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Name and email. A change is kept when the keyboard's done key is pressed or
/// the field is left.
class AccountFields extends StatefulWidget {
  const AccountFields({
    super.key,
    required this.name,
    required this.email,
    required this.onName,
    required this.onEmail,
  });

  final String name;
  final String email;

  /// Completes with whether the name was saved.
  final Future<bool> Function(String) onName;

  /// Completes once the person has confirmed or given up.
  final Future<void> Function(String) onEmail;

  @override
  State<AccountFields> createState() => _AccountFieldsState();
}

class _AccountFieldsState extends State<AccountFields> {
  late final _name = TextEditingController(text: widget.name);
  late final _email = TextEditingController(text: widget.email);
  late var _sentName = widget.name;
  var _askingEmail = false;

  @override
  void didUpdateWidget(AccountFields old) {
    super.didUpdateWidget(old);
    if (old.name != widget.name) _name.text = _sentName = widget.name;
    if (old.email != widget.email) _email.text = widget.email;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _name.text.trim();
    if (name == _sentName) return;
    _sentName = name;
    // Tried again next time if it did not work.
    if (!await widget.onName(name)) _sentName = widget.name;
  }

  Future<void> _saveEmail() async {
    final email = _email.text.trim();
    if (_askingEmail || email == widget.email) return;
    _askingEmail = true;
    await widget.onEmail(email);
    _askingEmail = false;
    // The address changes only once the link in it is opened.
    if (mounted) _email.text = widget.email;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _saveName(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(
            context.tr(LocaleKeys.name),
            child: Focus(
              onFocusChange: (hasFocus) => hasFocus ? null : _saveName(),
              child: TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _saveName(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FieldLabel(
            context.tr(LocaleKeys.email),
            child: Focus(
              onFocusChange: (hasFocus) => hasFocus ? null : _saveEmail(),
              child: TextField(
                controller: _email,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                onSubmitted: (_) => _saveEmail(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
