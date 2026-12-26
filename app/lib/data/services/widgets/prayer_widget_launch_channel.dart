import 'dart:async';

import 'package:flutter/services.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

import 'prayer_widget_launch.dart';

const _channelName = 'uz.vasl.app/prayer_widget_launch';

class PrayerWidgetLaunchChannel implements PrayerWidgetLaunches {
  PrayerWidgetLaunchChannel({required this.supported}) {
    if (supported) _channel.setMethodCallHandler(_handle);
  }

  final bool supported;
  final MethodChannel _channel = const MethodChannel(_channelName);
  final StreamController<PrayerWidgetDestination> _opens =
      StreamController.broadcast();

  Future<void> _handle(MethodCall call) async {
    if (call.method != 'open') return;
    final destination = _decode(call.arguments);
    if (destination != null) _opens.add(destination);
  }

  @override
  Future<PrayerWidgetDestination?> takeInitial() async {
    if (!supported) return null;
    try {
      return _decode(await _channel.invokeMethod<String>('takeInitial'));
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<PrayerWidgetDestination> watch() => _opens.stream;

  void dispose() {
    if (supported) _channel.setMethodCallHandler(null);
    unawaited(_opens.close());
  }

  PrayerWidgetDestination? _decode(Object? value) {
    if (value is! String) return null;
    return PrayerWidgetDestination.values.asNameMap()[value];
  }
}
