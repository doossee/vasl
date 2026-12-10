import '../../../domain/models/qibla.dart';

abstract interface class Qibla {
  /// Degrees clockwise from true north, or null without a usable origin.
  Future<double?> loadBearing();

  /// Opens a new compass session for the currently confirmed city.
  Stream<QiblaGuidance> watchGuidance();
}
