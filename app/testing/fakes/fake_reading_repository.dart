import 'package:vasl/data/repositories/reading_repository.dart';
import 'package:vasl/domain/models/reading_book.dart';

class FakeReadingRepository implements ReadingRepository {
  final _books = <int, ReadingBook>{};
  int _nextId = 1;

  @override
  Future<List<ReadingBook>> listBooks() async =>
      List.unmodifiable(_books.values);

  @override
  Future<ReadingBook> create(ReadingBookDraft draft) async {
    draft.validate();
    final id = _nextId++;
    return _books[id] = ReadingBook(id: id, draft: draft, currentPage: 0);
  }

  @override
  Future<ReadingBook> setCategory(int id, ReadingCategory category) async {
    final book = _requireBook(id);
    return _books[id] = ReadingBook(
      id: id,
      draft: book.draft.withCategory(category),
      currentPage: book.currentPage,
    );
  }

  @override
  Future<ReadingBook> advance(int id, ReadingIncrement increment) async {
    final book = _requireBook(id);
    return _writePage(book, book.pageAfter(increment));
  }

  @override
  Future<ReadingBook> correctPage(int id, int page) async {
    final book = _requireBook(id);
    book.validatePage(page);
    return _writePage(book, page);
  }

  ReadingBook _requireBook(int id) =>
      _books[id] ?? (throw StateError('Reading book $id does not exist'));

  ReadingBook _writePage(ReadingBook book, int page) => _books[book.id] =
      ReadingBook(id: book.id, draft: book.draft, currentPage: page);
}
