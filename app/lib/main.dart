import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'ui/settings/view_models/settings_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Amiri',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final container = ProviderContainer();
  await container.read(appSettingsProvider.notifier).loaded;
  runApp(
    UncontrolledProviderScope(container: container, child: const VaslApp()),
  );
}
