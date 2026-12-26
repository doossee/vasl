import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/qibla.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import '../../prayer/widgets/prayer_city_picker_screen.dart';
import '../view_models/qibla_view_model.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(qiblaViewModelProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _showInfo() async {
    final l10n = AppLocalizations.of(context);
    final tips = [
      l10n.qiblaTipFlat,
      l10n.qiblaTipLocation,
      l10n.qiblaTipInterference,
    ];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.qiblaInfoTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, tip) in tips.indexed) ...[
                if (index > 0) const SizedBox(height: VaslSpace.s12),
                Text(tip),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('qibla-info-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(qiblaViewModelProvider);
    final viewModel = ref.read(qiblaViewModelProvider.notifier);
    final city = ref.watch(prayerCityProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.screenEdge,
        title: Text(l10n.tabQibla),
        actions: [
          IconButton(
            key: const Key('qibla-info'),
            tooltip: l10n.qiblaInfoTitle,
            onPressed: () => unawaited(_showInfo()),
            icon: Icon(Icons.info_outline, semanticLabel: l10n.qiblaInfoTitle),
          ),
          const SizedBox(width: VaslSpace.s12),
        ],
      ),
      body: VaslBackdrop(
        style: VaslBackdropStyle.waves,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            children: [
              state.when(
                skipLoadingOnRefresh: false,
                loading: () => _QiblaMessage(l10n.qiblaLoading),
                error: (_, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QiblaMessage(l10n.qiblaLoadError, error: true),
                    const SizedBox(height: VaslSpace.s8),
                    OutlinedButton(
                      key: const Key('qibla-retry'),
                      onPressed: viewModel.retry,
                      child: Text(l10n.prayerTimetableRetry),
                    ),
                  ],
                ),
                data: (guidance) =>
                    _QiblaContent(guidance: guidance, cityName: city?.name),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QiblaContent extends StatelessWidget {
  const _QiblaContent({required this.guidance, required this.cityName});

  final QiblaGuidance guidance;
  final String? cityName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final message = _statusMessage(l10n, guidance);
    final bearing = guidance.bearing;

    if (guidance.status == QiblaStatus.locationUnavailable || bearing == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(message, key: const Key('qibla-status')),
          ),
          const SizedBox(height: VaslSpace.s16),
          OutlinedButton(
            key: const Key('qibla-choose-city'),
            onPressed: () => unawaited(
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const PrayerCityPickerScreen(),
                ),
              ),
            ),
            child: Text(l10n.prayerCityChoose),
          ),
        ],
      );
    }

    final degrees = l10n.qiblaDegrees(
      NumberFormat('0.00', l10n.localeName).format(bearing),
    );
    final compassSize = VaslSpace.s64 * 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cityName != null) ...[
          Text(
            l10n.qiblaCity(cityName!),
            textAlign: TextAlign.center,
            style: theme.bodySmall,
          ),
          const SizedBox(height: VaslSpace.s12),
        ],
        Center(
          child: Semantics(
            key: const Key('qibla-compass'),
            container: true,
            label: l10n.qiblaCompassLabel,
            value: message,
            excludeSemantics: true,
            child: SizedBox(
              width: compassSize,
              height: compassSize,
              child: CustomPaint(
                painter: _CompassPainter.from(context, guidance),
              ),
            ),
          ),
        ),
        const SizedBox(height: VaslSpace.s24),
        Semantics(
          key: const Key('qibla-bearing'),
          container: true,
          label: l10n.qiblaBearingLabel,
          value: degrees,
          excludeSemantics: true,
          child: Column(
            children: [
              Text(l10n.qiblaBearingLabel, style: theme.bodySmall),
              const SizedBox(height: VaslSpace.s4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(degrees, style: theme.displayMedium),
              ),
            ],
          ),
        ),
        const SizedBox(height: VaslSpace.s24),
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            key: const Key('qibla-status'),
            textAlign: TextAlign.center,
            style: theme.titleMedium,
          ),
        ),
      ],
    );
  }
}

String _statusMessage(AppLocalizations l10n, QiblaGuidance guidance) {
  switch (guidance.status) {
    case QiblaStatus.locationUnavailable:
      return l10n.qiblaLocationUnavailable;
    case QiblaStatus.headingUnavailable:
      return l10n.qiblaHeadingUnavailable;
    case QiblaStatus.calibrationNeeded:
      return l10n.qiblaCalibrationHint;
    case QiblaStatus.turning:
      final turn = guidance.turn ?? 0;
      final degrees = NumberFormat.decimalPattern(l10n.localeName)
          .format(turn.abs().round());
      return turn >= 0
          ? l10n.qiblaTurnClockwise(degrees)
          : l10n.qiblaTurnCounterclockwise(degrees);
    case QiblaStatus.aligned:
      return l10n.qiblaAligned;
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.northDegrees,
    required this.arrowDegrees,
    required this.aligned,
  });

  factory _CompassPainter.from(BuildContext context, QiblaGuidance guidance) {
    final colors = VaslColors.of(context);
    final bearing = guidance.bearing ?? 0;
    final turn = guidance.turn;
    final hasHeading =
        turn != null &&
        (guidance.status == QiblaStatus.turning ||
            guidance.status == QiblaStatus.aligned);
    return _CompassPainter(
      muted: colors.muted,
      hairline: colors.hairline,
      accent: colors.accent,
      northDegrees: hasHeading ? -(bearing - turn) : 0,
      arrowDegrees: hasHeading ? turn : bearing,
      aligned: guidance.status == QiblaStatus.aligned,
    );
  }

  final Color muted;
  final Color hairline;
  final Color accent;
  final double northDegrees;
  final double arrowDegrees;
  final bool aligned;

  static const _ticks = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - VaslSize.hairline;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = VaslSize.hairline
      ..color = hairline;
    canvas.drawCircle(center, radius, ring);

    final tick = Paint()
      ..color = muted
      ..strokeWidth = VaslSize.hairline
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < _ticks; index++) {
      final angle = index * math.pi * 2 / _ticks;
      final cardinal = index == 0 || index == _ticks ~/ 2;
      final inner = radius - (cardinal ? VaslSpace.s12 : VaslSpace.s8);
      final outer = radius - VaslSpace.s4;
      final direction = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawLine(
        center + direction * inner,
        center + direction * outer,
        tick,
      );
    }

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(northDegrees * math.pi / 180);
    final north = Path()
      ..moveTo(0, -radius + VaslSpace.s16)
      ..lineTo(-VaslSpace.s4, -radius + VaslSpace.s24)
      ..lineTo(VaslSpace.s4, -radius + VaslSpace.s24)
      ..close();
    canvas
      ..drawPath(north, Paint()..color = muted)
      ..restore();

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(arrowDegrees * math.pi / 180);
    final needle = Path()
      ..moveTo(0, -radius + VaslSpace.s32)
      ..lineTo(VaslSpace.s8, radius - VaslSpace.s32)
      ..lineTo(0, radius - VaslSpace.s32 - VaslSpace.s8)
      ..lineTo(-VaslSpace.s8, radius - VaslSpace.s32)
      ..close();
    if (aligned) {
      canvas.drawPath(
        needle,
        Paint()
          ..color = accent.withValues(alpha: VaslTint.glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, VaslSpace.s8),
      );
    }
    canvas
      ..drawPath(needle, Paint()..color = accent)
      ..drawCircle(Offset.zero, VaslSpace.s4, Paint()..color = accent)
      ..restore();
  }

  @override
  bool shouldRepaint(_CompassPainter oldDelegate) =>
      oldDelegate.muted != muted ||
      oldDelegate.hairline != hairline ||
      oldDelegate.accent != accent ||
      oldDelegate.northDegrees != northDegrees ||
      oldDelegate.arrowDegrees != arrowDegrees ||
      oldDelegate.aligned != aligned;
}

class _QiblaMessage extends StatelessWidget {
  const _QiblaMessage(this.label, {this.error = false});

  final String label;
  final bool error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      label,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: error
            ? VaslColors.of(context).error
            : VaslColors.of(context).muted,
      ),
    ),
  );
}
