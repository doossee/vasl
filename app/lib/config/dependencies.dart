import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/data/services/haptics.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final zikrRepositoryProvider = Provider<ZikrRepository>(
  (ref) => throw UnimplementedError('Configure a zikr repository.'),
);

final hapticsProvider = Provider<ZikrHaptics>(
  (ref) => throw UnimplementedError('Configure zikr haptics.'),
);
