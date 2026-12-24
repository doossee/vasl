import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_journal.dart';

class PrayerWeekSummary {
  PrayerWeekSummary({required this.week, required this.fasting});

  final PrayerJournalWeek week;
  final FastingLedger fasting;
}

final prayerWeekProvider = FutureProvider.autoDispose
    .family<PrayerWeekSummary, DateTime>((ref, lastDay) async {
      final repository = ref.watch(prayerJournalRepositoryProvider);
      final week = await repository.loadWeek(lastDay);
      final fasting = await repository.loadFastingLedger();
      return PrayerWeekSummary(week: week, fasting: fasting);
    }, retry: (_, _) => null);
