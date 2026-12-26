import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/services/compass/qibla.dart';
import '../../../data/services/haptics.dart';
import '../../../domain/models/qibla.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

final qiblaViewModelProvider =
    NotifierProvider.autoDispose<QiblaViewModel, AsyncValue<QiblaGuidance>>(
      QiblaViewModel.new,
    );

class QiblaViewModel extends Notifier<AsyncValue<QiblaGuidance>> {
  StreamIterator<QiblaGuidance>? _iterator;
  int _generation = 0;
  QiblaStatus? _lastStatus;

  @override
  AsyncValue<QiblaGuidance> build() {
    final qibla = ref.watch(qiblaProvider);
    final haptics = ref.read(hapticsProvider);
    final city = ref.watch(prayerCityProvider);
    final generation = ++_generation;
    final previous = _iterator;
    _iterator = null;
    if (previous != null) unawaited(previous.cancel());
    ref.onDispose(() {
      if (_generation != generation) return;
      _generation++;
      final iterator = _iterator;
      _iterator = null;
      if (iterator != null) unawaited(iterator.cancel());
    });
    if (city.isLoading) return const AsyncLoading();
    if (city.hasError) return AsyncError(city.error!, city.stackTrace!);
    if (ref.mounted) unawaited(_start(generation, qibla, haptics));
    return const AsyncLoading();
  }

  Future<void> _start(int generation, Qibla qibla, ZikrHaptics haptics) async {
    if (generation != _generation || !ref.mounted) return;
    _lastStatus = null;
    var received = false;
    StreamIterator<QiblaGuidance>? iterator;
    try {
      iterator = StreamIterator<QiblaGuidance>(qibla.watchGuidance());
      _iterator = iterator;
      while (await iterator.moveNext()) {
        if (generation != _generation || !ref.mounted) return;
        final guidance = iterator.current;
        received = true;
        _handle(guidance, haptics);
        state = AsyncData(guidance);
      }
      if (!received && generation == _generation && ref.mounted) {
        state = AsyncError(StateError('No qibla guidance'), StackTrace.current);
      }
    } catch (error, stackTrace) {
      unawaited(iterator?.cancel());
      if (generation == _generation && ref.mounted) {
        state = AsyncError(error, stackTrace);
      }
    }
  }

  void _handle(QiblaGuidance guidance, ZikrHaptics haptics) {
    if (guidance.status == QiblaStatus.aligned &&
        _lastStatus != QiblaStatus.aligned) {
      haptics.tap();
    }
    _lastStatus = guidance.status;
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
