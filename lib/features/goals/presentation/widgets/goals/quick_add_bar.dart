import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/bottom_bar.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_node.dart';

/// Names a new goal and carries the name into the form.
class QuickAddBar extends StatefulWidget {
  const QuickAddBar({super.key});

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _add() {
    final title = _title.text.trim();
    _title.clear();
    FocusScope.of(context).unfocus();
    context.push(AppRoutes.newGoal(title));
  }

  @override
  Widget build(BuildContext context) {
    return BottomBar(
      aboveTabBar: true,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _title,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(maxTitleLength),
              ],
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(
                hintText: context.tr(LocaleKeys.name_a_new_goal),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: _add,
            child: Text(context.tr(LocaleKeys.add)),
          ),
        ],
      ),
    );
  }
}
