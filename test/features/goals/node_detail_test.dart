import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/goals/presentation/screens/node_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const _tall = Size(400, 1800);

void main() {
  testWidgets('a step is finished with its slider', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.node('speak'));
    expect(find.text('30%'), findsOne);

    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOne);
    expect(find.text('Mark as not done'), findsOne);
  });

  testWidgets('breaking a step down keeps what was done', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.node('speak'));

    await tester.tap(find.text('Break this into smaller steps'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Join a club');
    await tester.tap(find.text('Add step'));
    await tester.pumpAndSettle();

    expect(find.byType(NodeDetailScreen), findsOne);
    expect(find.text('Join a club'), findsOne);
    expect(find.text('0 of 1 done, 30%'), findsOne);
  });

  testWidgets('notes are kept when leaving at once', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.node('speak'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Anything worth remembering'),
      'Ask Sam about the club',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await openPlace(tester, AppRoutes.node('speak'));

    expect(find.text('Ask Sam about the club'), findsOne);
  });

  testWidgets('a typed address becomes a web link', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.node('speak'));

    await tester.enterText(
      find.widgetWithText(TextField, 'Paste a link'),
      'www.example.com/talk',
    );
    await tester.tap(find.text('Add link'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextButton, 'example.com/talk'), findsOne);
  });

  testWidgets('a quiet branch says so', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.node('talk'));

    expect(find.textContaining('Quiet for 31 days.'), findsOne);
  });
}
