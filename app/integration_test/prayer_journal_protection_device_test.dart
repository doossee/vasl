import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/data/services/prayer_journal_protection.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the platform seals, opens and authenticates journal bytes', (
    _,
  ) async {
    final protection = PrayerJournalProtection();
    final source = Uint8List.fromList([10, 20, 30, 40]);

    final sealed = await protection.seal(source);
    final second = await protection.seal(source);

    expect(sealed, isNot(orderedEquals(source)));
    expect(second, isNot(orderedEquals(sealed)));
    expect(await PrayerJournalProtection().open(sealed), orderedEquals(source));

    final tampered = Uint8List.fromList(sealed);
    tampered[tampered.length - 1] ^= 1;
    await expectLater(
      protection.open(tampered),
      throwsA(isA<PlatformException>()),
    );
  });
}
