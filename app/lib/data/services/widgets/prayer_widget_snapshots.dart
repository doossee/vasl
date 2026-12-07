import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

abstract interface class PrayerWidgetSnapshots {
  Future<PrayerWidgetState> read();
  Future<void> refresh();
}
