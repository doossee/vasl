import 'dart:async';

import 'package:vasl/data/services/widgets/prayer_widget_launch.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

class FakePrayerWidgetLaunches implements PrayerWidgetLaunches {
  FakePrayerWidgetLaunches({this.initial});

  PrayerWidgetDestination? initial;
  final StreamController<PrayerWidgetDestination> _opens =
      StreamController.broadcast();

  @override
  Future<PrayerWidgetDestination?> takeInitial() async {
    final destination = initial;
    initial = null;
    return destination;
  }

  @override
  Stream<PrayerWidgetDestination> watch() => _opens.stream;

  void emit(PrayerWidgetDestination destination) => _opens.add(destination);

  Future<void> dispose() => _opens.close();
}
