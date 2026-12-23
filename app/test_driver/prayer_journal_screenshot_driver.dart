import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final output = Directory(
    Platform.environment['VASL_PRAYER_JOURNAL_SCREENSHOT_DIR'] ??
        'build/prayer-journal-screenshots',
  );
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      await output.create(recursive: true);
      await File('${output.path}/$name.png').writeAsBytes(bytes);
      return true;
    },
  );
}
