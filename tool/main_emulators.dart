import 'package:goal_tree/main.dart';

import 'local_firebase.dart';

/// The app on the local Firebase emulators, so trying it touches no real data.
/// Debug builds only: `flutter run -t tool/main_emulators.dart`.
Future<void> main() => startGoalTree(connect: useLocalFirebase);
