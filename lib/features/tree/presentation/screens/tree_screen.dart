import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/tree_layout/tree_layout.dart';
import '../../../../core/widgets/page_scaffold.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../goals/data/models/goal_forest.dart';
import '../../../goals/data/models/goal_rules.dart';
import '../../../goals/presentation/cubits/goals_cubit.dart';
import '../../../goals/presentation/cubits/goals_state.dart';
import '../../../goals/presentation/goal_actions.dart';
import '../../../settings/presentation/cubits/appearance_cubit.dart';
import '../cubits/tree_view_cubit.dart';
import '../cubits/tree_view_state.dart';
import '../tree_camera.dart';
import '../tree_scene.dart';
import '../widgets/canvas/tree_canvas.dart';
import '../widgets/canvas/tree_content.dart';
import '../widgets/overlay/tree_toolbar.dart';
import '../widgets/overlay/tree_top_bar.dart';
import '../widgets/panel/tree_panel.dart';

/// One goal drawn as a tree that can be moved, zoomed and folded.
class TreeScreen extends StatefulWidget {
  const TreeScreen({super.key, required this.goalId, this.selectId});

  final String goalId;

  /// A node to open the tree on.
  final String? selectId;

  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  final _camera = TreeCamera();
  late var _selectedId = widget.selectId ?? widget.goalId;

  @override
  void initState() {
    super.initState();
    final state = context.read<GoalsCubit>().state;
    if (state case GoalsLoaded(:final forest)) {
      if (forest.find(_selectedId) != null) {
        context.read<TreeViewCubit>().unfold([
          for (final parent in forest.lineageOf(_selectedId).skip(1)) parent.id,
        ]);
      }
    }
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  TreeScene _scene(
    GoalForest forest,
    TreeViewState view,
    TreeDirection direction,
  ) => TreeScene(
    forest: forest,
    goalId: widget.goalId,
    open: view.open,
    direction: direction,
    rightToLeft: Directionality.of(context) == TextDirection.rtl,
  );

  /// Selects a node, and lets an automatic view move to it.
  void _select(String id) => setState(() => _selectedId = id);

  /// After folding, the tapped card stays where the finger left it.
  void _fold(GoalForest forest, TreeScene scene, String id) {
    final cubit = context.read<TreeViewCubit>();
    final open = cubit.state.open;
    final next = _scene(
      forest,
      TreeViewState(
        open: open.contains(id) ? open.difference({id}) : {...open, id},
      ),
      context.read<AppearanceCubit>().state.treeDirection,
    );
    final before = scene.find(id);
    final after = next.find(id);
    if (before != null && after != null) {
      _camera.hold(before.rect.center, after.rect.center);
    }
    cubit.toggle(id);
    _select(id);
  }

  void _showQuiet(List<String> quiet) {
    final id = quiet[(quiet.indexOf(_selectedId) + 1) % quiet.length];
    context.read<TreeViewCubit>().unfold([id]);
    _camera.reset();
    _select(id);
  }

  Future<void> _addStep(String parentId) async {
    final id = await context.push<String>(AppRoutes.addStep(parentId));
    if (id == null || !mounted) return;
    _camera.reset();
    _select(id);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GoalsCubit>().state;
    final view = context.watch<TreeViewCubit>().state;
    final direction = context.select(
      (AppearanceCubit cubit) => cubit.state.treeDirection,
    );
    final forest = state is GoalsLoaded ? state.forest : null;

    if (forest == null || forest.find(widget.goalId) == null) {
      // Deleted, or not read yet.
      return PageScaffold(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: RoundIconButton(
              icon: Icons.close_rounded,
              label: context.tr(LocaleKeys.close),
              onPressed: () => context.go(AppRoutes.goals),
            ),
          ),
        ),
        body: const SizedBox.shrink(),
      );
    }

    final branchNodes = forest.branchOf(widget.goalId);
    final ids = {for (final node in branchNodes) node.id};
    final selectedId = ids.contains(_selectedId) ? _selectedId : widget.goalId;
    final scene = _scene(forest, view, direction);
    final branches = [
      for (final node in branchNodes.skip(1))
        if (forest.hasChildren(node.id)) node.id,
    ];
    final anyOpen = branches.any(view.open.contains);
    final quiet = [
      for (final child in forest.childrenOf(widget.goalId))
        if (forest.isStalled(child.id)) child.id,
    ];
    final cubit = context.read<TreeViewCubit>();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: TreeCanvas(
              camera: _camera,
              scene: scene,
              focusId: selectedId,
              content: TreeContent(
                forest: forest,
                scene: scene,
                open: view.open,
                selectedId: selectedId,
                onSelect: _select,
                onToggleDone: (id) =>
                    setDoneWithUndo(context, id, done: !forest.isDone(id)),
                onFold: (id) => _fold(forest, scene, id),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: TreeTopBar(
              quietCount: quiet.length,
              onShowQuiet: () => _showQuiet(quiet),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: TreeToolbar(
                direction: direction,
                anyOpen: anyOpen,
                onDirection: () {
                  _camera.reset();
                  context.read<AppearanceCubit>().toggleTreeDirection();
                },
                onFoldAll: () {
                  _camera.reset();
                  anyOpen ? cubit.fold(branches) : cubit.unfold(branches);
                },
                onZoomOut: () => _camera.zoomBy(0.8),
                onZoomIn: () => _camera.zoomBy(1.25),
                onFit: () => _camera.showAll(scene.bounds),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: TreePanel(
        forest: forest,
        nodeId: selectedId,
        onAddStep: () => _addStep(selectedId),
      ),
    );
  }
}
