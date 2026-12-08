import 'package:drift/drift.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/domain/models/reading_book.dart';

import 'reading_repository.dart';

class DriftReadingRepository implements ReadingRepository {
  DriftReadingRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<ReadingBook>> listBooks() async {
    final query = _database.select(_database.readingBooks)
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return (await query.get()).map(_readBook).toList(growable: false);
  }

  @override
  Future<ReadingBook> create(ReadingBookDraft draft) async {
    draft.validate();
    final row = await _database
        .into(_database.readingBooks)
        .insertReturning(
          ReadingBooksCompanion.insert(
            title: draft.title,
            totalPages: draft.totalPages,
            categoryKey: draft.category.name,
          ),
        );
    return _readBook(row);
  }

  @override
  Future<ReadingBook> setCategory(int id, ReadingCategory category) =>
      _write(id, ReadingBooksCompanion(categoryKey: Value(category.name)));

  @override
  Future<ReadingBook> advance(int id, ReadingIncrement increment) =>
      _updatePage(id, (book) => book.pageAfter(increment));

  @override
  Future<ReadingBook> correctPage(int id, int page) => _updatePage(id, (book) {
    book.validatePage(page);
    return page;
  });

  Future<ReadingBook> _updatePage(int id, int Function(ReadingBook) pageFor) =>
      _database.transaction(() async {
        final query = _database.select(_database.readingBooks)
          ..where((row) => row.id.equals(id));
        final row = await query.getSingleOrNull();
        if (row == null) throw StateError('Reading book $id does not exist');

        final book = _readBook(row);
        final page = pageFor(book);
        if (page == book.currentPage) return book;

        return _write(id, ReadingBooksCompanion(currentPage: Value(page)));
      });

  Future<ReadingBook> _write(int id, ReadingBooksCompanion values) async {
    final query = _database.update(_database.readingBooks)
      ..where((row) => row.id.equals(id));
    final rows = await query.writeReturning(values);
    if (rows.isEmpty) throw StateError('Reading book $id does not exist');

    return _readBook(rows.single);
  }
}

ReadingBook _readBook(ReadingBookRecord row) => ReadingBook(
  id: row.id,
  draft: ReadingBookDraft(
    title: row.title,
    totalPages: row.totalPages,
    category: ReadingCategory.values.byName(row.categoryKey),
  ),
  currentPage: row.currentPage,
);
