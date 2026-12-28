import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../../repositories/prayer_location_repository.dart';
import 'foreground_location.dart';

class GeolocatorForegroundLocation implements ForegroundLocation {
  GeolocatorForegroundLocation({
    Future<bool> Function()? isServiceEnabled,
    Future<LocationPermission> Function()? checkPermission,
    Future<LocationPermission> Function()? requestPermission,
    Future<Position> Function()? getPosition,
    Future<bool> Function()? openLocationSettings,
  }) : _isServiceEnabled =
           isServiceEnabled ?? Geolocator.isLocationServiceEnabled,
       _checkPermission = checkPermission ?? Geolocator.checkPermission,
       _requestPermission = requestPermission ?? Geolocator.requestPermission,
       _getPosition = getPosition ?? _readPosition,
       _openLocationSettings =
           openLocationSettings ?? Geolocator.openLocationSettings;

  final Future<bool> Function() _isServiceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<Position> Function() _getPosition;
  final Future<bool> Function() _openLocationSettings;
  bool _knownPermanentDenial = false;
  Future<PrayerLocationAccess>? _pendingRequest;

  @override
  Future<PrayerLocationAccess> checkAccess() async {
    if (!await _isServiceEnabled()) return PrayerLocationAccess.disabled;
    return _permissionResult(await _checkPermission());
  }

  @override
  Future<PrayerLocationAccess> requestPermission() async {
    final pending = _pendingRequest ??= _requestForegroundPermission();
    try {
      return await pending;
    } finally {
      if (identical(_pendingRequest, pending)) _pendingRequest = null;
    }
  }

  Future<PrayerLocationAccess> _requestForegroundPermission() async {
    final access = await checkAccess();
    if (access != PrayerLocationAccess.denied ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return access;
    }
    return _permissionResult(await _requestPermission());
  }

  PrayerLocationAccess _permissionResult(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.whileInUse || LocationPermission.always:
        _knownPermanentDenial = false;
        return PrayerLocationAccess.available;
      case LocationPermission.deniedForever:
        _knownPermanentDenial = true;
        return PrayerLocationAccess.deniedPermanently;
      case LocationPermission.denied || LocationPermission.unableToDetermine:
        // On Android, checkPermission reports denied for both denial states.
        return _knownPermanentDenial
            ? PrayerLocationAccess.deniedPermanently
            : PrayerLocationAccess.denied;
    }
  }

  @override
  Future<void> openLocationSettings() async {
    await _openLocationSettings();
  }

  @override
  Future<DevicePosition?> currentPosition() async {
    final binding = WidgetsBinding.instance;
    if (binding.lifecycleState != AppLifecycleState.resumed) return null;

    final observation = _ForegroundRead();
    binding.addObserver(observation);
    try {
      final fix = await _getPosition();
      return observation.leftForeground
          ? null
          : (latitude: fix.latitude, longitude: fix.longitude);
    } on TimeoutException {
      return null;
    } on PositionUpdateException {
      return null;
    } on LocationServiceDisabledException {
      return null;
    } on PermissionDeniedException {
      return null;
    } finally {
      binding.removeObserver(observation);
    }
  }

  static Future<Position> _readPosition() => Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(timeLimit: Duration(seconds: 10)),
  );
}

class _ForegroundRead with WidgetsBindingObserver {
  bool leftForeground = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) leftForeground = true;
  }
}
