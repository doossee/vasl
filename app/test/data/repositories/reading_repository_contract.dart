import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/reading_repository.dart';
import 'package:vasl/domain/models/reading_book.dart';

const example = ReadingBookDraft(
  title: 'Example',
  totalPages: 100,
  category: ReadingCategory.general,
);

void readingRepositoryContract(ReadingRepository Function() repository) {
  group('Requirement: Create a local book', () {
    test('creates a 100-page book at zero progress', () async {
      final books = repository();

      final book = await books.create(example);

      expect(book.draft.title, 'Example');
      expect(book.draft.totalPages, 100);
      expect(book.draft.category, ReadingCategory.general);
      expect(book.currentPage, 0);
      expect(book.progressPercentage, 0);
      expect(book.isComplete, isFalse);
      expect((await books.listBooks()).single.id, book.id);
    });

    test('rejects a blank title and totals of zero and minus one', () async {
      final books = repository();

      for (final (title, totalPages) in [
        ('   ', 100),
        ('Example', 0),
        ('Example', -1),
      ]) {
        await expectLater(
          books.create(
            ReadingBookDraft(
              title: title,
              totalPages: totalPages,
              category: ReadingCategory.general,
            ),
          ),
          throwsArgumentError,
        );
      }
      expect(await books.listBooks(), isEmpty);
    });
  });

  group('Requirement: Update a book category', () {
    test(
      'changing general to fiction preserves page 12 and the other book',
      () async {
        final books = repository();
        final book = await books.create(example);
        final other = await books.create(example);
        await books.correctPage(book.id, 12);

        final updated = await books.setCategory(
          book.id,
          ReadingCategory.fiction,
        );

        expect(updated.draft.category, ReadingCategory.fiction);
        expect(updated.currentPage, 12);
        final saved = await books.listBooks();
        expect(saved.map((book) => book.id), [book.id, other.id]);
        expect(saved.last.draft.category, ReadingCategory.general);
        expect(saved.last.currentPage, 0);
      },
    );
  });

  group('Requirement: Record and correct progress', () {
    test('shortcuts advance to 1, 6 and 16', () async {
      final books = repository();
      final book = await books.create(example);

      final one = await books.advance(book.id, ReadingIncrement.one);
      final six = await books.advance(book.id, ReadingIncrement.five);
      final sixteen = await books.advance(book.id, ReadingIncrement.ten);

      expect(
        [one.currentPage, six.currentPage, sixteen.currentPage],
        [1, 6, 16],
      );
    });

    test(
      '97 plus 10 stops at 100 and another shortcut leaves it complete',
      () async {
        final books = repository();
        final book = await books.create(example);
        await books.correctPage(book.id, 97);

        final completed = await books.advance(book.id, ReadingIncrement.ten);
        final unchanged = await books.advance(book.id, ReadingIncrement.one);

        expect(completed.currentPage, 100);
        expect(completed.progressPercentage, 100);
        expect(completed.isComplete, isTrue);
        expect(unchanged.currentPage, 100);
      },
    );

    test('corrects a completed book to 96 and then to zero', () async {
      final books = repository();
      final book = await books.create(example);
      expect((await books.correctPage(book.id, 100)).isComplete, isTrue);

      final corrected = await books.correctPage(book.id, 96);
      final reset = await books.correctPage(book.id, 0);

      expect(corrected.currentPage, 96);
      expect(corrected.progressPercentage, 96);
      expect(corrected.isComplete, isFalse);
      expect(reset.progressPercentage, 0);
    });

    test('rejects corrections to -1 and 101 at page 96', () async {
      final books = repository();
      final book = await books.create(example);
      await books.correctPage(book.id, 96);

      await expectLater(books.correctPage(book.id, -1), throwsArgumentError);
      await expectLater(books.correctPage(book.id, 101), throwsArgumentError);

      expect((await books.listBooks()).single.currentPage, 96);
    });

    test('concurrent shortcuts retain both advances', () async {
      final books = repository();
      final book = await books.create(example);

      await Future.wait([
        books.advance(book.id, ReadingIncrement.five),
        books.advance(book.id, ReadingIncrement.ten),
      ]);

      expect((await books.listBooks()).single.currentPage, 15);
    });

    test(
      'writes to an unknown book fail without changing saved books',
      () async {
        final books = repository();
        final book = await books.create(example);
        final missingId = book.id + 1;

        await expectLater(
          books.setCategory(missingId, ReadingCategory.islamic),
          throwsStateError,
        );
        await expectLater(
          books.advance(missingId, ReadingIncrement.one),
          throwsStateError,
        );
        await expectLater(books.correctPage(missingId, 12), throwsStateError);

        expect((await books.listBooks()).single.id, book.id);
      },
    );
  });
}
