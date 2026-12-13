import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_city.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../view_models/prayer_location_view_model.dart';

class PrayerCitySuggestionDialog extends ConsumerStatefulWidget {
  const PrayerCitySuggestionDialog({super.key, required this.city});

  final PrayerCity city;

  @override
  ConsumerState<PrayerCitySuggestionDialog> createState() =>
      _PrayerCitySuggestionDialogState();
}

class _PrayerCitySuggestionDialogState
    extends ConsumerState<PrayerCitySuggestionDialog> {
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _confirm() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(prayerLocationViewModelProvider.notifier)
          .select(widget.city);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(prayerCityProvider).value;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.prayerCitySuggestion(widget.city.name)),
        content: _saveFailed
            ? Semantics(
                liveRegion: true,
                child: Text(
                  l10n.prayerCitySaveError,
                  style: TextStyle(color: VaslColors.of(context).error),
                ),
              )
            : selected == null
            ? Text(widget.city.timeZoneId)
            : Text(l10n.prayerCityCurrent(selected.name)),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _saving ? null : _confirm,
            child: Text(l10n.prayerCityConfirm),
          ),
        ],
      ),
    );
  }
}
