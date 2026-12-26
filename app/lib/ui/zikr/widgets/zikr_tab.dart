import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/zikr.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/zikr_controller.dart';
import 'zikr_count_screen.dart';
import 'zikr_picker_screen.dart';

/// The open round, or the list of zikrs when no round is open.
class ZikrTab extends ConsumerStatefulWidget {
  const ZikrTab({super.key, this.sequences});

  final List<ZikrSequence>? sequences;

  @override
  ConsumerState<ZikrTab> createState() => _ZikrTabState();
}

class _ZikrTabState extends ConsumerState<ZikrTab> {
  bool _picking = false;

  @override
  Widget build(BuildContext context) {
    final hasRound = ref.watch(
      zikrControllerProvider.select((state) => state.sequence != null),
    );
    if (_picking || !hasRound) {
      return ZikrPickerScreen(
        sequences: widget.sequences,
        onOpened: () => setState(() => _picking = false),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('zikr-list'),
          tooltip: AppLocalizations.of(context).tabZikr,
          icon: Icon(
            Icons.arrow_back_outlined,
            semanticLabel: AppLocalizations.of(context).tabZikr,
          ),
          onPressed: () => setState(() => _picking = true),
        ),
      ),
      body: const ZikrCountScreen(),
    );
  }
}
