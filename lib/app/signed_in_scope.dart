import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/reminders/presentation/widgets/reminder_scheduler.dart';
import '../features/goals/data/datasources/node_data_source.dart';
import '../features/goals/data/repositories/node_repository.dart';
import '../features/goals/presentation/cubits/goals_cubit.dart';
import '../features/tree/presentation/cubits/tree_view_cubit.dart';

/// Everything that belongs to one signed-in person. It is thrown away when
/// they sign out, so nothing of theirs reaches the next person.
class SignedInScope extends StatefulWidget {
  const SignedInScope({
    super.key,
    required this.createNodes,
    required this.child,
  });

  final NodeDataSource Function() createNodes;
  final Widget child;

  @override
  State<SignedInScope> createState() => _SignedInScopeState();
}

class _SignedInScopeState extends State<SignedInScope> {
  late final NodeDataSource _nodes = widget.createNodes();

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<NodeDataSource>.value(
      value: _nodes,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => GoalsCubit(NodeRepository(_nodes))),
          BlocProvider(create: (_) => TreeViewCubit()),
        ],
        child: ReminderScheduler(child: widget.child),
      ),
    );
  }
}
