import 'dart:math' as math;

import '../../../l10n/app_localizations.dart';

enum HabitLifeArea {
  physical,
  social,
  financial,
  educational,
  spiritual;

  static HabitLifeArea? fromCategory(String key) => switch (key) {
    'physical' || 'health' => physical,
    'social' => social,
    'financial' => financial,
    'educational' || 'learning' => educational,
    'spiritual' => spiritual,
    _ => null,
  };

  String label(AppLocalizations l10n) => switch (this) {
    physical => l10n.habitAnalysisPhysical,
    social => l10n.habitAnalysisSocial,
    financial => l10n.habitAnalysisFinancial,
    educational => l10n.habitAnalysisEducational,
    spiritual => l10n.habitAnalysisSpiritual,
  };

  double get angle => 2 * math.pi * index / values.length;
}
