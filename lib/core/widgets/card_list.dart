import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'app_card.dart';

/// Rows in one card, separated by lines.
class CardList extends StatelessWidget {
  const CardList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).extension<AppPalette>()!.line;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: line),
            child,
          ],
        ],
      ),
    );
  }
}
