import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

abstract interface class PrayerWidgetLaunches {
  Future<PrayerWidgetDestination?> takeInitial();

  Stream<PrayerWidgetDestination> watch();
}
