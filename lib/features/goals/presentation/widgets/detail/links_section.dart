import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/field_label.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/node_link.dart';
import '../../../data/models/web_link.dart';
import 'link_row.dart';

class LinksSection extends StatefulWidget {
  const LinksSection({super.key, required this.links, required this.onAdd});

  final List<NodeLink> links;
  final ValueChanged<NodeLink> onAdd;

  @override
  State<LinksSection> createState() => _LinksSectionState();
}

class _LinksSectionState extends State<LinksSection> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final link = webLink(_text.text);
    if (link == null) return;
    _text.clear();
    widget.onAdd(link);
  }

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      context.tr(LocaleKeys.links),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final link in widget.links) LinkRow(link: link),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(
                    hintText: context.tr(LocaleKeys.paste_a_link),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _add,
                child: Text(context.tr(LocaleKeys.add_link)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
