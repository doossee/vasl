import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_journal.dart';

final prayerWeekProvider = FutureProvider.autoDispose
    .family<PrayerJournalWeek, DateTime>(
      (ref, lastDay) =>
          ref.watch(prayerJournalRepositoryProvider).loadWeek(lastDay),
      retry: (_, _) => null,
    );
