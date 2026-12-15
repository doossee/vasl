import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import 'prayer_time_labels.dart';

const _minAngle = 12;
const _maxAngle = 20;
const _maxOffset = 60;
final _decimalAngle = RegExp(r'^\d+(?:\.\d+)?$');
final _wholeMinutes = RegExp(r'^[+-]?\d+$');

class PrayerCalculationSettingsScreen extends StatefulWidget {
  const PrayerCalculationSettingsScreen({
    super.key,
    required this.settings,
    required this.onSave,
  });

  final PrayerCalculationSettings settings;
  final Future<bool> Function(PrayerCalculationSettings) onSave;

  @override
  State<PrayerCalculationSettingsScreen> createState() =>
      _PrayerCalculationSettingsScreenState();
}

class _PrayerCalculationSettingsScreenState
    extends State<PrayerCalculationSettingsScreen> {
  final _form = GlobalKey<FormState>();
  final _offsets = <PrayerTime, int>{};
  late PrayerMethod _method = widget.settings.method;
  late PrayerAsrRule _asrRule = widget.settings.asrRule;
  late PrayerHighLatitudeRule? _highLatitudeRule =
      widget.settings.highLatitudeRule;
  double? _fajrAngle;
  double? _ishaAngle;
  bool _saving = false;
  bool _invalid = false;
  bool _saveFailed = false;

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final form = _form.currentState!;
    if (!form.validate()) {
      setState(() => _invalid = true);
      return;
    }

    _offsets.clear();
    form.save();
    setState(() {
      _saving = true;
      _invalid = false;
      _saveFailed = false;
    });
    final saved = await widget.onSave(
      PrayerCalculationSettings(
        method: _method,
        asrRule: _asrRule,
        highLatitudeRule: _highLatitudeRule,
        fajrAngle: _fajrAngle,
        ishaAngle: _ishaAngle,
        offsets: _offsets,
        hijriCorrection: widget.settings.hijriCorrection,
      ),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final separator = NumberFormat.decimalPattern(l10n.localeName)
        .symbols
        .DECIMAL_SEP;
    final error = _invalid
        ? l10n.prayerCalculationInvalid
        : _saveFailed
        ? l10n.prayerCalculationSaveError
        : null;

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !_saving,
          titleSpacing: VaslSpace.s8,
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
          title: Text(l10n.prayerCalculationSettings, maxLines: 2),
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            child: Form(
              key: _form,
              autovalidateMode: _invalid
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<PrayerMethod>(
                    key: const Key('prayer-calculation-method'),
                    decoration: InputDecoration(
                      labelText: l10n.prayerCalculationMethod,
                    ),
                    initialValue: _method,
                    isExpanded: true,
                    itemHeight: null,
                    items: [
                      DropdownMenuItem(
                        value: PrayerMethod.localDefault,
                        child: Text(l10n.prayerCalculationLocal),
                      ),
                      DropdownMenuItem(
                        value: PrayerMethod.muslimWorldLeague,
                        child: Text(l10n.prayerCalculationMwl),
                      ),
                      DropdownMenuItem(
                        value: PrayerMethod.karachi,
                        child: Text(l10n.prayerCalculationKarachi),
                      ),
                      DropdownMenuItem(
                        value: PrayerMethod.custom,
                        child: Text(l10n.prayerCalculationCustom),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) _method = value;
                          },
                  ),
                  const SizedBox(height: VaslSpace.s16),
                  DropdownButtonFormField<PrayerAsrRule>(
                    key: const Key('prayer-calculation-asr-rule'),
                    decoration: InputDecoration(
                      labelText: l10n.prayerCalculationAsrRule,
                    ),
                    initialValue: _asrRule,
                    isExpanded: true,
                    itemHeight: null,
                    items: [
                      DropdownMenuItem(
                        value: PrayerAsrRule.hanafi,
                        child: Text(l10n.prayerCalculationHanafi),
                      ),
                      DropdownMenuItem(
                        value: PrayerAsrRule.standard,
                        child: Text(l10n.prayerCalculationStandard),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) _asrRule = value;
                          },
                  ),
                  const SizedBox(height: VaslSpace.s16),
                  DropdownButtonFormField<PrayerHighLatitudeRule>(
                    key: const Key('prayer-calculation-high-latitude'),
                    decoration: InputDecoration(
                      labelText: l10n.prayerCalculationHighLatitude,
                    ),
                    initialValue: _highLatitudeRule,
                    isExpanded: true,
                    itemHeight: null,
                    items: [
                      DropdownMenuItem(
                        child: Text(l10n.prayerCalculationRuleDefault),
                      ),
                      DropdownMenuItem(
                        value: PrayerHighLatitudeRule.middleOfNight,
                        child: Text(l10n.prayerAdditionalMiddleOfNight),
                      ),
                      DropdownMenuItem(
                        value: PrayerHighLatitudeRule.seventhOfNight,
                        child: Text(l10n.prayerCalculationSeventh),
                      ),
                      DropdownMenuItem(
                        value: PrayerHighLatitudeRule.twilightAngle,
                        child: Text(l10n.prayerCalculationAngleRule),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => _highLatitudeRule = value,
                  ),
                  const SizedBox(height: VaslSpace.sectionGap),
                  Text(l10n.prayerCalculationAngles, style: theme.titleMedium),
                  const SizedBox(height: VaslSpace.s12),
                  _AngleField(
                    key: const Key('prayer-calculation-fajr-angle'),
                    label: l10n.prayerCalculationFajrAngle,
                    initial: widget.settings.fajrAngle,
                    separator: separator,
                    enabled: !_saving,
                    onSaved: (value) => _fajrAngle = value,
                  ),
                  const SizedBox(height: VaslSpace.s16),
                  _AngleField(
                    key: const Key('prayer-calculation-isha-angle'),
                    label: l10n.prayerCalculationIshaAngle,
                    initial: widget.settings.ishaAngle,
                    separator: separator,
                    enabled: !_saving,
                    onSaved: (value) => _ishaAngle = value,
                  ),
                  const SizedBox(height: VaslSpace.sectionGap),
                  Text(l10n.prayerCalculationOffsets, style: theme.titleMedium),
                  for (final prayer in PrayerTime.values) ...[
                    const SizedBox(height: VaslSpace.s12),
                    TextFormField(
                      key: Key('prayer-calculation-offset-${prayer.name}'),
                      initialValue: _signed(
                        widget.settings.offsets[prayer] ?? 0,
                      ),
                      enabled: !_saving,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: prayerName(l10n, prayer),
                        suffixText: l10n.prayerCalculationMinutes,
                      ),
                      validator: (text) => _offset(text) == null
                          ? l10n.prayerCalculationOffsetError(
                              _signed(-_maxOffset),
                              _signed(_maxOffset),
                            )
                          : null,
                      onSaved: (text) {
                        final minutes = _offset(text)!;
                        if (minutes != 0) _offsets[prayer] = minutes;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(
            VaslSpace.screenEdge,
            VaslSpace.s8,
            VaslSpace.screenEdge,
            VaslSpace.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_saving) const LinearProgressIndicator(),
              if (error != null) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: theme.bodyMedium?.copyWith(
                      color: VaslColors.of(context).error,
                    ),
                  ),
                ),
                const SizedBox(height: VaslSpace.s8),
              ],
              Wrap(
                alignment: WrapAlignment.end,
                spacing: VaslSpace.s8,
                runSpacing: VaslSpace.s8,
                children: [
                  OutlinedButton(
                    key: const Key('prayer-calculation-cancel'),
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  FilledButton(
                    key: const Key('prayer-calculation-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AngleField extends StatelessWidget {
  const _AngleField({
    super.key,
    required this.label,
    required this.initial,
    required this.separator,
    required this.enabled,
    required this.onSaved,
  });

  final String label;
  final double? initial;
  final String separator;
  final bool enabled;
  final ValueChanged<double?> onSaved;

  double? _parse(String? text) {
    final decimal = text?.trim().replaceAll(separator, '.') ?? '';
    return _decimalAngle.hasMatch(decimal) ? double.tryParse(decimal) : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      initialValue: initial
          ?.toString()
          .replaceFirst(RegExp(r'\.0$'), '')
          .replaceAll('.', separator),
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: l10n.prayerCalculationAngleDefault,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        suffixText: l10n.prayerCalculationDegrees,
      ),
      validator: (text) {
        if (text == null || text.trim().isEmpty) return null;
        final angle = _parse(text);
        return angle != null &&
                angle.isFinite &&
                angle >= _minAngle &&
                angle <= _maxAngle
            ? null
            : l10n.prayerCalculationAngleError(_minAngle, _maxAngle);
      },
      onSaved: (text) => onSaved(_parse(text)),
    );
  }
}

int? _offset(String? text) {
  final signed = text?.trim().replaceAll('−', '-') ?? '';
  if (signed.isEmpty) return 0;
  if (!_wholeMinutes.hasMatch(signed)) return null;
  final value = int.tryParse(signed);
  return value != null && value >= -_maxOffset && value <= _maxOffset
      ? value
      : null;
}

String _signed(int value) => switch (value) {
  < 0 => '−${-value}',
  > 0 => '+$value',
  _ => '0',
};
