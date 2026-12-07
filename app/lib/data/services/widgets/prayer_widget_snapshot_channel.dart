import 'package:flutter/services.dart';

const _channel = MethodChannel('uz.vasl.app/prayer_widget_snapshot');

class PrayerWidgetSnapshotChannel {
  PrayerWidgetSnapshotChannel({required this._supported});

  final bool _supported;
  String? _fallback;

  Future<String?> read() async =>
      _supported ? _channel.invokeMethod<String>('read') : _fallback;

  Future<void> publish(String? payload) async {
    if (_supported) {
      await _channel.invokeMethod<void>('publish', payload);
    } else {
      _fallback = payload;
    }
  }
}
