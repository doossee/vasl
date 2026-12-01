import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/zikr.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/zikr_controller.dart';
import '../view_models/zikr_picker_view_model.dart';
import 'custom_zikr_form.dart';
import 'zikr_row.dart';

class ZikrPickerScreen extends ConsumerWidget {
  const ZikrPickerScreen({super.key, required this.onOpened, this.sequences});

  final VoidCallback onOpened;

  /// The ready-made zikrs; null means the catalog visible in this build.
  final List<ZikrSequence>? sequences;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    ZikrSequence sequence,
  ) async {
    await ref.read(zikrControllerProvider.notifier).start(sequence);
    if (context.mounted) onOpened();
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final created = await Navigator.of(context).push(
      MaterialPageRoute<ZikrSequence>(builder: (_) => const CustomZikrForm()),
    );
    if (created != null && context.mounted) await _open(context, ref, created);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ZikrSequence sequence,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          scrollable: true,
          icon: Icon(
            Icons.error_outline_outlined,
            size: VaslSize.target,
            color: VaslColors.of(context).accent,
          ),
          title: Text(
            l10n.deleteCustomTitle(name),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsOverflowAlignment: OverflowBarAlignment.center,
          actionsOverflowButtonSpacing: VaslSpace.s8,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: VaslColors.of(context).error,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await ref.read(zikrPickerProvider.notifier).delete(sequence.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(zikrControllerProvider);
    final custom = ref.watch(zikrPickerProvider).value ?? const [];
    final tag = localeTag(Localizations.localeOf(context));

    final progress = state.progress;
    final open = progress == null || progress.isComplete
        ? null
        : state.sequence;
    final ready = [
      for (final sequence in sequences ?? ref.watch(zikrCatalogProvider))
        if (sequence.id != open?.id) sequence,
    ];
    final customIds = {for (final sequence in custom) sequence.id};

    Widget row(ZikrSequence sequence) => Padding(
      padding: const EdgeInsets.only(bottom: VaslSpace.s12),
      child: ZikrRow(
        key: Key('zikr-${sequence.id}'),
        sequence: sequence,
        tag: tag,
        openCount: sequence == open ? progress!.total : null,
        onTap: () => unawaited(_open(context, ref, sequence)),
        onDelete: customIds.contains(sequence.id)
            ? () => unawaited(
                _delete(context, ref, sequence, sequence.nameFor(tag)),
              )
            : null,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.screenEdge,
        title: Text(l10n.tabZikr),
      ),
      body: VaslBackdrop(
        style: VaslBackdropStyle.ring,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: VaslSpace.screenEdge,
            vertical: VaslSpace.s16,
          ),
          children: [
            if (open != null) row(open),
            if (ready.isNotEmpty) ...[
              _Header(l10n.readyZikrs),
              for (final sequence in ready) row(sequence),
            ],
            _Header(l10n.myZikrs),
            for (final sequence in custom)
              if (sequence.id != open?.id) row(sequence),
            NewZikrRow(
              key: const Key('zikr-new'),
              onTap: () => unawaited(_create(context, ref)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: VaslSpace.s12, bottom: VaslSpace.s12),
      child: Semantics(
        header: true,
        // Not muted: the header can scroll over the ring.
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
