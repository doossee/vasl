import 'dart:async';

import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import 'haptics.dart';

class VibrationHaptics implements ZikrHaptics {
  const VibrationHaptics();

  @override
  void tap() => unawaited(_vibrate(duration: 40));

  @override
  void stageDone() => unawaited(_vibrate(duration: 400));

  @override
  void sequenceDone() =>
      unawaited(_vibrate(pattern: const [0, 150, 120, 150, 120, 150]));

  Future<void> _vibrate({
    int duration = 40,
    List<int> pattern = const [],
  }) async {
    try {
      await Vibration.vibrate(duration: duration, pattern: pattern);
    } on MissingPluginException {
      return;
    } on PlatformException {
      // Feedback is optional on devices that cannot play the vibration.
      return;
    }
  }
}
