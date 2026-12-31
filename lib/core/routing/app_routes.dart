/// Every place in the app that can be opened.
abstract final class AppRoutes {
  static const goals = '/goals';
  static const reminders = '/reminders';
  static const settings = '/settings';

  static const signIn = '/sign-in';
  static const language = '/language';
  static const account = '/account';

  static const newGoalPath = '/new';
  static const nodePath = '/node/:id';
  static const editNodePath = '/node/:id/edit';
  static const addStepPath = '/node/:id/add';
  static const treePath = '/tree/:id';

  static String newGoal([String title = '']) => Uri(
    path: newGoalPath,
    queryParameters: title.isEmpty ? null : {'title': title},
  ).toString();

  static String node(String id) => '/node/$id';

  static String editNode(String id) => '/node/$id/edit';

  static String addStep(String parentId) => '/node/$parentId/add';

  /// The tree of a goal, optionally with one of its nodes picked.
  static String tree(String goalId, {String? select}) => Uri(
    path: '/tree/$goalId',
    queryParameters: select == null ? null : {'select': select},
  ).toString();
}
