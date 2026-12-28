import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/zikr.dart';

final zikrPickerProvider =
    AsyncNotifierProvider<ZikrPickerViewModel, List<ZikrSequence>>(
      ZikrPickerViewModel.new,
    );

/// The person's own zikrs.
class ZikrPickerViewModel extends AsyncNotifier<List<ZikrSequence>> {
  @override
  Future<List<ZikrSequence>> build() =>
      ref.watch(zikrRepositoryProvider).customSequences();

  /// Saves a zikr from validated input; null when it could not be saved.
  Future<ZikrSequence?> save(
    String phrase,
    String target, {
    String? arabic,
  }) async {
    final name = {'*': phrase.trim()};
    final trimmedArabic = arabic?.trim();
    try {
      final repository = ref.read(zikrRepositoryProvider);
      final taken = {for (final s in await repository.customSequences()) s.id};
      var stamp = ref.read(clockProvider)().microsecondsSinceEpoch;
      while (taken.contains('custom_$stamp')) {
        stamp++;
      }
      final id = 'custom_$stamp';
      final sequence = ZikrSequence(
        id: id,
        name: name,
        stages: [
          ZikrStage(
            phrase: ZikrPhrase(
              id: id,
              arabic: trimmedArabic == null || trimmedArabic.isEmpty
                  ? null
                  : trimmedArabic,
              translit: name,
              meaning: const {},
              reviewed: true,
            ),
            target: int.parse(target.trim()),
          ),
        ],
      );
      await repository.saveCustom(sequence);
      ref.invalidateSelf();
      return sequence;
    } catch (_) {
      return null;
    }
  }

  /// A zikr that could not be deleted stays in the list.
  Future<void> delete(String id) async {
    try {
      await ref.read(zikrRepositoryProvider).deleteCustom(id);
    } catch (_) {
      return;
    }
    ref.invalidateSelf();
  }
}
