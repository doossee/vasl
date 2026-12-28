import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/repositories/prayer_location_repository.dart';
import '../../../domain/models/prayer_city.dart';

final prayerCityProvider = FutureProvider<PrayerCity?>(
  (ref) => ref.watch(prayerLocationRepositoryProvider).loadSelectedCity(),
);

final prayerCityListProvider = FutureProvider.autoDispose<List<PrayerCity>>(
  (ref) => ref.watch(prayerLocationRepositoryProvider).listCities(),
);

final prayerCitySearchProvider = FutureProvider.autoDispose
    .family<List<PrayerCity>, String>(
      (ref, query) =>
          ref.watch(prayerLocationRepositoryProvider).searchCities(query),
    );

final prayerLocationViewModelProvider =
    NotifierProvider<PrayerLocationViewModel, AsyncValue<PrayerLocationCheck>?>(
      PrayerLocationViewModel.new,
    );

class PrayerLocationViewModel
    extends Notifier<AsyncValue<PrayerLocationCheck>?> {
  bool _requestingPermission = false;
  bool _refreshQueued = false;
  Completer<void>? _queuedRequest;
  int _selectionRevision = 0;
  bool _saving = false;

  @override
  AsyncValue<PrayerLocationCheck>? build() => null;

  Future<void> check({bool requestPermission = false}) async {
    if (state?.value?.suggestedCity != null) return;
    if (state?.isLoading ?? false) {
      if (requestPermission) {
        return (_queuedRequest ??= Completer<void>()).future;
      }
      if (!_requestingPermission) _refreshQueued = true;
      return;
    }

    final selectionRevision = _selectionRevision;
    _requestingPermission = requestPermission;
    state = const AsyncLoading();
    try {
      final repository = ref.read(prayerLocationRepositoryProvider);
      if (requestPermission) {
        final access = await repository.requestForegroundPermission();
        _requestingPermission = false;
        if (!ref.mounted) return;
        if (access != PrayerLocationAccess.available) {
          state = AsyncData((access: access, suggestedCity: null));
          return;
        }
      }

      final result = await repository.checkForTravel();
      if (!ref.mounted) return;
      state = AsyncData((
        access: result.access,
        suggestedCity: !_saving && selectionRevision == _selectionRevision
            ? result.suggestedCity
            : null,
      ));
    } catch (error, stackTrace) {
      if (ref.mounted) state = AsyncError(error, stackTrace);
    } finally {
      _requestingPermission = false;
      final queuedRequest = _queuedRequest;
      _queuedRequest = null;
      if (ref.mounted) {
        if (queuedRequest != null) {
          _refreshQueued = false;
          unawaited(
            check(requestPermission: true).whenComplete(() {
              if (!queuedRequest.isCompleted) queuedRequest.complete();
            }),
          );
        } else if (_refreshQueued) {
          _refreshQueued = false;
          unawaited(check());
        }
      } else if (queuedRequest != null && !queuedRequest.isCompleted) {
        queuedRequest.complete();
      }
    }
  }

  Future<void> requestLocation({bool openLocationSettings = true}) async {
    await check(requestPermission: true);
    if (!ref.mounted || !openLocationSettings) return;
    if (state?.value?.access != PrayerLocationAccess.disabled) return;
    try {
      await ref.read(prayerLocationRepositoryProvider).openLocationSettings();
    } catch (_) {
      // The screen still shows the disabled-location status with manual search.
    }
  }

  Future<void> select(PrayerCity city) async {
    _selectionRevision++;
    _saving = true;
    try {
      await ref.read(prayerLocationRepositoryProvider).selectCity(city.id);
      if (ref.mounted) ref.invalidate(prayerCityProvider);
    } finally {
      _saving = false;
      _selectionRevision++;
    }
  }

  void dismissSuggestion() {
    final check = state?.value;
    if (check != null) {
      state = AsyncData((access: check.access, suggestedCity: null));
    }
  }
}
