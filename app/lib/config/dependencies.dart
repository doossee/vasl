import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/repositories/settings_repository_prefs.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/data/repositories/zikr_repository_drift.dart';
import 'package:vasl/data/services/haptics.dart';
import 'package:vasl/data/services/haptics_vibration.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryPrefs(),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(driftDatabase(name: 'vasl'));
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final zikrRepositoryProvider = Provider<ZikrRepository>(
  (ref) => DriftZikrRepository(ref.watch(appDatabaseProvider)),
);

final hapticsProvider = Provider<ZikrHaptics>(
  (ref) => const VibrationHaptics(),
);
