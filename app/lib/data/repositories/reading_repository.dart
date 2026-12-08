import 'package:vasl/domain/models/reading_book.dart';

abstract interface class ReadingRepository {
  Future<List<ReadingBook>> listBooks();
  Future<ReadingBook> create(ReadingBookDraft draft);
  Future<ReadingBook> setCategory(int id, ReadingCategory category);
  Future<ReadingBook> advance(int id, ReadingIncrement increment);
  Future<ReadingBook> correctPage(int id, int page);
}
