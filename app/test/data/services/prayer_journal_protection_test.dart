import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/prayer_journal_protection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('uz.vasl.app/prayer_journal_protection');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final protection = PrayerJournalProtection();

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'writes only the platform-sealed bytes and opens them on the same device',
    () async {
      final plain = Uint8List.fromList([1, 2, 3]);
      final sealed = Uint8List.fromList([22, 33, 44, 55]);
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'seal':
            expect(call.arguments, plain);
            return sealed;
          case 'open':
            expect(call.arguments, sealed);
            return plain;
          default:
            fail('Unexpected method');
        }
      });

      expect(await protection.seal(plain), sealed);
      expect(await protection.open(sealed), plain);
    },
  );

  test(
    'a transferred ciphertext is unavailable without the original device key',
    () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'open');
        return null;
      });

      expect(
        await protection.open(Uint8List.fromList([22, 33, 44, 55])),
        isNull,
      );
    },
  );

  test(
    'a platform error surfaces instead of turning into an empty journal',
    () async {
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(code: 'journal_protection');
      });

      await expectLater(
        protection.open(Uint8List.fromList([22, 33, 44, 55])),
        throwsA(isA<PlatformException>()),
      );
    },
  );
}
