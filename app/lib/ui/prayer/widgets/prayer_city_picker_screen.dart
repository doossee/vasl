import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/prayer_location_repository.dart';
import '../../../domain/models/prayer_city.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/prayer_location_view_model.dart';

class PrayerCityPickerScreen extends ConsumerStatefulWidget {
  const PrayerCityPickerScreen({super.key});

  @override
  ConsumerState<PrayerCityPickerScreen> createState() =>
      _PrayerCityPickerScreenState();
}

class _PrayerCityPickerScreenState
    extends ConsumerState<PrayerCityPickerScreen> {
  static const _pageSize = 500;
  static const _loadMoreThreshold = 800.0;

  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();
  String _query = '';
  int _visibleCount = _pageSize;
  int _totalCities = 0;
  bool _saving = false;
  bool _saveFailed = false;
  bool _awaitingLocationSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_requestLocation());
    });
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter > _loadMoreThreshold) return;
    if (_visibleCount >= _totalCities) return;
    final next = _visibleCount + _pageSize;
    setState(() {
      _visibleCount = next > _totalCities ? _totalCities : next;
    });
  }

  Future<void> _requestLocation({bool openLocationSettings = true}) async {
    await ref
        .read(prayerLocationViewModelProvider.notifier)
        .requestLocation(openLocationSettings: openLocationSettings);
    if (!mounted) return;
    if (openLocationSettings &&
        ref.read(prayerLocationViewModelProvider)?.value?.access ==
            PrayerLocationAccess.disabled) {
      _awaitingLocationSettings = true;
    }
  }

  void _onResume() {
    if (!_awaitingLocationSettings) return;
    _awaitingLocationSettings = false;
    unawaited(_requestLocation(openLocationSettings: false));
  }

  Future<void> _select(PrayerCity city) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref.read(prayerLocationViewModelProvider.notifier).select(city);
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
    final results = _query.isEmpty
        ? ref.watch(prayerCityListProvider)
        : ref.watch(prayerCitySearchProvider(_query));
    final cities = results.asData?.value ?? const <PrayerCity>[];
    _totalCities = cities.length;
    final visibleCount = cities.length < _visibleCount
        ? cities.length
        : _visibleCount;

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.prayerCityTitle)),
        body: SafeArea(
          child: CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(VaslSpace.screenEdge),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          labelText: l10n.prayerCitySearch,
                          prefixIcon: const Icon(Icons.search),
                        ),
                        textInputAction: TextInputAction.search,
                        onChanged: (query) => setState(() {
                          _query = query.trim();
                          _visibleCount = _pageSize;
                          _saveFailed = false;
                        }),
                      ),
                      const SizedBox(height: VaslSpace.s16),
                      _LocationAction(enabled: !_saving),
                      if (_saveFailed)
                        _CityStatus(l10n.prayerCitySaveError, error: true),
                      if (results.isLoading) const LinearProgressIndicator(),
                      if (results.hasError)
                        _CityStatus(l10n.prayerCitySearchError, error: true)
                      else if ((results.asData?.value.isEmpty ?? false))
                        _CityStatus(l10n.prayerCityNoResults),
                    ],
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: visibleCount,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  final isSelected = selected?.id == city.id;
                  final region = city.administrativeCode.isEmpty
                      ? city.countryCode
                      : '${city.countryCode}-${city.administrativeCode}';
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: VaslSpace.screenEdge,
                    ),
                    minTileHeight: VaslSize.target,
                    selected: isSelected,
                    title: Text(city.name),
                    subtitle: Text('$region · ${city.timeZoneId}'),
                    trailing: isSelected ? const Icon(Icons.check) : null,
                    onTap: _saving ? null : () => _select(city),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationAction extends ConsumerWidget {
  const _LocationAction({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(prayerLocationViewModelProvider);
    final check = state?.value;
    final loading = state?.isLoading ?? false;
    final status = switch (check?.access) {
      PrayerLocationAccess.denied => l10n.prayerCityLocationDenied,
      PrayerLocationAccess.deniedPermanently => l10n.prayerCityLocationBlocked,
      PrayerLocationAccess.disabled => l10n.prayerCityLocationDisabled,
      PrayerLocationAccess.available => l10n.prayerCityLocationAvailable,
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: loading || !enabled
              ? null
              : () => unawaited(
                  ref
                      .read(prayerLocationViewModelProvider.notifier)
                      .requestLocation(),
                ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: VaslColors.of(context).muted),
          ),
          icon: const Icon(Icons.my_location),
          label: Text(l10n.prayerCityUseLocation, textAlign: TextAlign.center),
        ),
        if (loading) const LinearProgressIndicator(),
        if (state?.hasError ?? false)
          _CityStatus(l10n.prayerCityLocationError, error: true)
        else if (status != null)
          _CityStatus(status),
      ],
    );
  }
}

class _CityStatus extends StatelessWidget {
  const _CityStatus(this.label, {this.error = false});

  final String label;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: VaslSpace.s8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: error ? colors.error : colors.muted),
        ),
      ),
    );
  }
}
