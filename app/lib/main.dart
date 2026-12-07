import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config/dependencies.dart';
import 'config/prayer_reminder_lifecycle.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/zikr/view_models/zikr_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  final app = await prepareApp(container);
  final widgetSnapshots = container.read(localPrayerWidgetSnapshotsProvider);
  final fajrAlarm = container.read(localFajrAlarmProvider);
  runApp(
    PrayerReminderLifecycle(
      reconcile: () async {
        await Future.wait([
          container.read(prayerRemindersProvider).reconcile(),
          widgetSnapshots.resume(),
          fajrAlarm.resume(),
        ]);
      },
      onPause: () {
        widgetSnapshots.pause();
        fajrAlarm.pause();
      },
      child: app,
    ),
  );
}

Future<Widget> prepareApp(ProviderContainer container) async {
  await container.read(appSettingsProvider.notifier).loaded;
  await container.read(zikrControllerProvider.notifier).restore();
  return UncontrolledProviderScope(
    container: container,
    child: const VaslApp(),
  );
}
