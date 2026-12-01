import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/zikr/view_models/zikr_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await prepareApp(ProviderContainer()));
}

Future<Widget> prepareApp(ProviderContainer container) async {
  await container.read(appSettingsProvider.notifier).loaded;
  await container.read(zikrControllerProvider.notifier).restore();
  return UncontrolledProviderScope(
    container: container,
    child: const VaslApp(),
  );
}
