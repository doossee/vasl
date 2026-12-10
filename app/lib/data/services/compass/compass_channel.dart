import 'package:flutter/services.dart';

import '../../../domain/models/prayer_city.dart';
import 'qibla_local.dart';

final class CompassChannel {
  const CompassChannel({required this.supported});

  static const _events = EventChannel('uz.vasl.app/compass');
  final bool supported;

  Stream<CompassReading> watch(PrayerCity city, DateTime at) {
    if (!supported) return const Stream.empty();

    return _events
        .receiveBroadcastStream({
          'latitude': city.latitude,
          'longitude': city.longitude,
          'at': at.millisecondsSinceEpoch,
        })
        .map((event) {
          final reading = event as Map<Object?, Object?>;
          final heading = (reading['heading'] as num?)?.toDouble();
          return (
            heading: heading != null && heading.isFinite ? heading % 360 : null,
            needsCalibration: reading['needsCalibration'] == true,
          );
        });
  }
}
