import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/services/prayer_journal_protection.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const phase = String.fromEnvironment('VASL_JOURNAL_TRANSFER_PHASE');
  if (phase.isNotEmpty) {
    _transferTest(phase);
    return;
  }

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
    debugPrint('VASL_JOURNAL_NATIVE_SMOKE_OK');
  });
}

void _transferTest(String phase) {
  testWidgets('journal backup and transfer: $phase', (_) async {
    final providers = ProviderContainer();
    final journal = providers.read(prayerJournalRepositoryProvider);
    addTearDown(providers.dispose);

    final prayerDay = DateTime.utc(2026, 12, 6);
    final firstExempt = DateTime.utc(2026, 12, 4);
    final lastExempt = DateTime.utc(2026, 12, 5);
    final missedDay = DateTime.utc(2026, 3, 5);

    if (phase == 'seed') {
      await journal.savePrayer(prayerDay, PrayerTime.fajr, PrayerMark.late);
      await journal.saveExemption(firstExempt, lastExemptDay: lastExempt);
      await journal.saveMissedFast(missedDay);
    }
    if (phase == 'seed' || phase == 'source') {
      expect(
        (await journal.loadDay(prayerDay)).marks[PrayerTime.fajr],
        PrayerMark.late,
      );
      expect((await journal.loadDay(firstExempt)).isExempt, isTrue);
      expect((await journal.loadDay(lastExempt)).isExempt, isTrue);
      final ledger = await journal.loadFastingLedger();
      expect(ledger.entries.single.missedDay, missedDay);
      expect(ledger.entries.single.reason, isNull);
      return;
    }

    final newMissedDay = DateTime.utc(2026, 3, 6);
    expect((await journal.loadDay(prayerDay)).marks, isEmpty);
    expect(await journal.loadExemptions(), isEmpty);
    if (phase == 'destination') {
      expect((await journal.loadFastingLedger()).entries, isEmpty);
      await journal.saveMissedFast(newMissedDay);
    } else {
      expect(phase, 'destination-reopen');
    }
    expect(
      (await journal.loadFastingLedger()).entries.single.missedDay,
      newMissedDay,
    );
  });
}
