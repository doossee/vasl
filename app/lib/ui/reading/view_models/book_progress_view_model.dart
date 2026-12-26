import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/reading_book.dart';
import 'reading_journal_view_model.dart';

final bookProgressProvider = AsyncNotifierProvider.autoDispose
    .family<BookProgressViewModel, ReadingBook, int>(BookProgressViewModel.new);

class BookProgressViewModel extends AsyncNotifier<ReadingBook> {
  BookProgressViewModel(this.bookId);

  final int bookId;

  @override
  Future<ReadingBook> build() async {
    final books = await ref.watch(readingRepositoryProvider).listBooks();
    return books.firstWhere((book) => book.id == bookId);
  }

  Future<void> advance(ReadingIncrement increment) async {
    final updated = await ref
        .read(readingRepositoryProvider)
        .advance(bookId, increment);
    _apply(updated);
  }

  Future<void> correct(int page) async {
    final updated = await ref
        .read(readingRepositoryProvider)
        .correctPage(bookId, page);
    _apply(updated);
  }

  void _apply(ReadingBook updated) {
    if (!ref.mounted) return;
    state = AsyncData(updated);
    ref.read(readingJournalProvider.notifier).replaceBook(updated);
  }
}
