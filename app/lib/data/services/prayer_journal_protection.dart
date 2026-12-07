import 'dart:typed_data';

import 'package:flutter/services.dart';

/// The platform protects journal data with a key that stays on its device.
class PrayerJournalProtection {
  static const _channel = MethodChannel(
    'uz.vasl.app/prayer_journal_protection',
  );

  Future<Uint8List> seal(Uint8List data) async {
    final sealed = await _channel.invokeMethod<Uint8List>('seal', data);
    if (sealed == null) throw StateError('The journal payload was not sealed.');
    return sealed;
  }

  /// Returns null if this installation has no key for a restored journal.
  Future<Uint8List?> open(Uint8List data) =>
      _channel.invokeMethod<Uint8List>('open', data);
}
