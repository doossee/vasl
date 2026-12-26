import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/reading_book.dart';

final readingJournalProvider =
    AsyncNotifierProvider<ReadingJournalViewModel, List<ReadingBook>>(
      ReadingJournalViewModel.new,
      retry: (_, _) => null,
    );

class ReadingJournalViewModel extends AsyncNotifier<List<ReadingBook>> {
  @override
  Future<List<ReadingBook>> build() =>
      ref.watch(readingRepositoryProvider).listBooks();

  Future<void> addBook(ReadingBookDraft draft) async {
    final repository = ref.read(readingRepositoryProvider);
    final created = await repository.create(draft);
    final current = state.asData?.value ?? const <ReadingBook>[];
    final books = [...current.where((book) => book.id != created.id), created]
      ..sort((a, b) => a.id.compareTo(b.id));
    if (ref.mounted) state = AsyncData(List.unmodifiable(books));
  }
}
