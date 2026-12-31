import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Runs the on-device tests and keeps their screenshots in build/e2e.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final file = await File('build/e2e/$name.png').create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
);
