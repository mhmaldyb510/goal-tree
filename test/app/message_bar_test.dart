import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/widgets/app_shell.dart';
import 'package:goal_tree/core/widgets/app_tab_bar.dart';
import 'package:goal_tree/core/widgets/show_app_message.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('sits above the tab bar and undoes on request', (tester) async {
    await pumpApp(tester);
    var undone = 0;

    showAppMessage(
      tester.element(find.byType(AppShell)),
      'Step deleted',
      onUndo: () => undone++,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Step deleted')).dy,
      lessThan(tester.getTopLeft(find.byType(AppTabBar)).dy),
    );

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(undone, 1);
    expect(find.text('Step deleted'), findsNothing);
  });

  testWidgets('goes away after six seconds, even with Undo', (tester) async {
    await pumpApp(tester);

    showAppMessage(
      tester.element(find.byType(AppShell)),
      'Step deleted',
      onUndo: () {},
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Step deleted'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Step deleted'), findsNothing);
  });
}
