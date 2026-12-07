import 'package:vasl/data/services/widgets/prayer_widget_snapshots.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

class FakePrayerWidgetSnapshots implements PrayerWidgetSnapshots {
  FakePrayerWidgetSnapshots({required this._clock, required this._load});

  final DateTime Function() _clock;
  final Future<PrayerWidgetSnapshot?> Function() _load;
  PrayerWidgetSnapshot? _snapshot;

  @override
  Future<PrayerWidgetState> read() async =>
      PrayerWidgetState.at(_snapshot, _clock());

  @override
  Future<void> refresh() async {
    _snapshot = await _load();
  }
}
