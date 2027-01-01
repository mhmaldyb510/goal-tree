import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tree/core/routing/app_routes.dart';
import 'package:goal_tree/features/goals/data/datasources/node_mock_data_source.dart';
import 'package:goal_tree/features/mermaid/data/datasources/mermaid_file_mock_data_source.dart';
import 'package:goal_tree/features/mermaid/presentation/mermaid_file_name.dart';
import 'package:goal_tree/features/mermaid/presentation/widgets/export/export_preview.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const _tall = Size(360, 1200);

String preview(WidgetTester tester) =>
    tester.widget<ExportPreview>(find.byType(ExportPreview)).text;

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('a file is named after what it holds', () {
    expect(mermaidFileName('Move to the USA!'), 'move-to-the-usa.mmd');
    expect(mermaidFileName('الانتقال إلى أمريكا'), 'الانتقال-إلى-أمريكا.mmd');
    expect(mermaidFileName('🎯'), 'goals.mmd');
    expect(mermaidFileName('a' * 80), '${'a' * 60}.mmd');
  });

  testWidgets('all goals, or one, with or without details', (tester) async {
    await pumpApp(tester, size: _tall);
    await openPlace(tester, AppRoutes.export());

    expect(preview(tester), startsWith('graph TD'));
    expect(preview(tester), contains('Move to the USA'));
    expect(preview(tester), contains('Run a marathon'));
    expect(preview(tester), contains('%% @n'));

    await tap(tester, find.text('Keep progress and details'));
    expect(preview(tester), isNot(contains('%%')));
    expect(find.text('Only the boxes and lines'), findsOne);

    await tap(
      tester,
      find.byType(DropdownButtonFormField<String>, skipOffstage: false),
    );
    await tap(tester, find.text('Run a marathon').last);
    expect(preview(tester), isNot(contains('Move to the USA')));
    expect(preview(tester), contains('Run a marathon'));
  });

  testWidgets('saves a file and copies the text', (tester) async {
    final files = MermaidFileMockDataSource();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpApp(tester, files: files, size: _tall);
    await openPlace(tester, AppRoutes.export());

    await tap(tester, find.text('Save .mmd file'));
    expect(find.text('Saved my-goals.mmd'), findsOne);
    expect(files.saved['my-goals.mmd'], startsWith('graph TD'));

    await tap(tester, find.text('Copy text'));
    expect(find.text('Copied'), findsOne);
    expect(copied, files.saved['my-goals.mmd']);

    files.error = Exception('disk full');
    await tap(tester, find.text('Save .mmd file'));
    expect(find.textContaining('could not be saved'), findsOne);
    expect(tester.takeException(), isNotNull);
  });

  testWidgets('a goal is exported from its tree', (tester) async {
    await pumpApp(tester, size: _tall);
    await tester.tap(find.text('Move to the USA').first);
    await tester.pumpAndSettle();

    await tap(tester, find.text('Export'));

    expect(preview(tester), contains('Move to the USA'));
    expect(preview(tester), isNot(contains('Run a marathon')));
  });

  testWidgets('has nothing to save without goals', (tester) async {
    await pumpApp(tester, nodes: NodeMockDataSource(), size: _tall);
    await openPlace(tester, AppRoutes.export());

    expect(find.byType(ExportPreview), findsNothing);
    final save = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(save.onPressed, isNull);
  });

  testWidgets('settings lead to both', (tester) async {
    await pumpApp(tester, size: _tall);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Export my goals'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('Export my goals'));
    expect(find.byType(ExportPreview), findsOne);
    await tap(tester, find.byTooltip('Back'));

    await tap(tester, find.text('Import a .mmd file'));
    expect(find.text('Import a tree'), findsOne);
  });
}
