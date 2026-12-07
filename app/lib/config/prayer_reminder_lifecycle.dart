import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';

class PrayerReminderLifecycle extends StatefulWidget {
  const PrayerReminderLifecycle({
    super.key,
    required this.reconcile,
    required this.child,
  });

  final Future<void> Function() reconcile;
  final Widget child;

  @override
  State<PrayerReminderLifecycle> createState() =>
      _PrayerReminderLifecycleState();
}

class _PrayerReminderLifecycleState extends State<PrayerReminderLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: () => unawaited(_reconcile()));
    prayerReminderChannel.setMethodCallHandler((call) async {
      if (call.method == 'changed') await _reconcile();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_reconcile());
    });
  }

  Future<void> _reconcile() async {
    try {
      await widget.reconcile();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'Vasl prayer reminders',
          context: ErrorDescription('while reconciling local prayer reminders'),
        ),
      );
    }
  }

  @override
  void dispose() {
    prayerReminderChannel.setMethodCallHandler(null);
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
