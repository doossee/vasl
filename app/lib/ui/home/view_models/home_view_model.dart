import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';

final todayTotalProvider = StreamProvider.autoDispose<int>((ref) {
  final day = ref.watch(todayProvider).value;
  if (day == null) return const Stream.empty();
  return ref.watch(zikrRepositoryProvider).watchDayTotal(day);
});
