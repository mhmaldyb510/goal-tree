import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../../../../generated/locale_keys.g.dart';

/// Back to the tree, and edit.
class DetailTopBar extends StatelessWidget {
  const DetailTopBar({super.key, required this.goalId, required this.nodeId});

  final String goalId;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RoundIconButton(
            icon: Icons.account_tree_outlined,
            label: context.tr(LocaleKeys.tree),
            onPressed: () => context
              ..go(AppRoutes.goals)
              ..push(AppRoutes.tree(goalId, select: nodeId)),
          ),
          RoundIconButton(
            icon: Icons.edit_outlined,
            label: context.tr(LocaleKeys.edit),
            onPressed: () => context.push(AppRoutes.editNode(nodeId)),
          ),
        ],
      ),
    );
  }
}
