import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/planner_recurrence.dart';

final plannerOccurrenceRepeatProvider = FutureProvider.autoDispose
    .family<PlannerRepeat, PlannerOccurrenceKey>((ref, key) async {
      final repeat = await ref
          .watch(plannerRecurrenceRepositoryProvider)
          .repeatFor(key);
      if (repeat == null) {
        throw StateError('No effective repeat for this occurrence');
      }
      return repeat;
    }, retry: (_, _) => null);
