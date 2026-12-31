import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/bottom_bar.dart';
import '../../../../../generated/locale_keys.g.dart';
import '../../../data/models/goal_forest.dart';
import '../../../data/models/goal_rules.dart';
import '../../goal_actions.dart';

/// The main action of the details screen.
class DoneButton extends StatelessWidget {
  const DoneButton({super.key, required this.forest, required this.nodeId});

  final GoalForest forest;
  final String nodeId;

  @override
  Widget build(BuildContext context) {
    final done = forest.isDone(nodeId);
    void toggle() => setDoneWithUndo(context, nodeId, done: !done);
    final label = Text(
      context.tr(
        done
            ? LocaleKeys.mark_as_not_done
            : forest.hasChildren(nodeId)
            ? LocaleKeys.mark_all_steps_as_done
            : LocaleKeys.mark_as_done,
      ),
    );

    return BottomBar(
      child: done
          ? OutlinedButton(onPressed: toggle, child: label)
          : FilledButton(onPressed: toggle, child: label),
    );
  }
}
