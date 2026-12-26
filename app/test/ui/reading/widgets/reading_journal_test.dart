import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/reading_book.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_reading_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

class _FailingSaveRepository extends FakeReadingRepository {
  @override
  Future<ReadingBook> create(ReadingBookDraft draft) async {
    throw StateError('disk full');
  }
}

class _FailRefreshAfterCreateRepository extends FakeReadingRepository {
  int created = 0;

  @override
  Future<ReadingBook> create(ReadingBookDraft draft) async {
    created++;
    return super.create(draft);
  }

  @override
  Future<List<ReadingBook>> listBooks() async {
    if (created > 0) throw StateError('refresh failed');
    return super.listBooks();
  }
}

class _FailOnceRepository extends FakeReadingRepository {
  int loads = 0;

  @override
  Future<List<ReadingBook>> listBooks() async {
    if (loads++ == 0) throw StateError('unreadable');
    return super.listBooks();
  }
}

Future<FakeReadingRepository> _pumpJournal(
  WidgetTester tester, {
  FakeReadingRepository? repository,
  String locale = 'en',
  String theme = 'light',
  Size size = const Size(360, 800),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final books = repository ?? FakeReadingRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            StoredSettings(localeTag: locale, themeMode: theme),
          ),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
        readingRepositoryProvider.overrideWithValue(books),
        prayerLocationRepositoryProvider.overrideWithValue(
          FakePrayerLocationRepository(cities: []),
        ),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository((_, _) => null),
        ),
        clockProvider.overrideWithValue(
          FakeClock(DateTime(2026, 12, 7, 12)).call,
        ),
      ],
      child: const VaslApp(),
    ),
  );
  await tester.pumpAndSettle();
  return books;
}

Future<void> _openJournal(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open-reading')));
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('reading-add-book')));
  await tester.tap(find.byKey(const Key('reading-add-book')));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('book-save')));
  await tester.tap(find.byKey(const Key('book-save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens an empty reading journal with the first-use action', (
    tester,
  ) async {
    await _pumpJournal(tester);
    expect(find.byKey(const Key('open-reading')), findsOneWidget);

    await _openJournal(tester);

    expect(find.text('Reading journal'), findsOneWidget);
    expect(find.text('Start a reading journal'), findsOneWidget);
    expect(
      find.text('Add a book to keep track of your reading.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reading-add-book')), findsOneWidget);
  });

  testWidgets('adds a 100-page general book at page zero', (tester) async {
    final books = await _pumpJournal(tester);
    await _openJournal(tester);
    await _openForm(tester);

    await tester.enterText(find.byKey(const Key('book-title')), 'Example');
    await tester.enterText(find.byKey(const Key('book-pages')), '100');
    await _save(tester);

    expect(find.text('Example'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Pages: 100'), findsOneWidget);
    final saved = (await books.listBooks()).single;
    expect(saved.draft.title, 'Example');
    expect(saved.draft.totalPages, 100);
    expect(saved.draft.category, ReadingCategory.general);
    expect(saved.currentPage, 0);
  });

  testWidgets('rejects a blank title and invalid page counts', (tester) async {
    final books = await _pumpJournal(tester);
    await _openJournal(tester);
    await _openForm(tester);

    await _save(tester);
    expect(find.text('Enter a book title'), findsOneWidget);
    expect(await books.listBooks(), isEmpty);

    await tester.enterText(find.byKey(const Key('book-title')), 'Example');
    for (final value in ['0', '-1', 'abc']) {
      await tester.enterText(find.byKey(const Key('book-pages')), value);
      await _save(tester);
      expect(
        find.text('Enter a positive number of pages'),
        findsOneWidget,
        reason: value,
      );
      expect(await books.listBooks(), isEmpty);
    }
  });

  testWidgets('cancel discards the book form', (tester) async {
    final books = await _pumpJournal(tester);
    await _openJournal(tester);
    await _openForm(tester);
    await tester.enterText(find.byKey(const Key('book-title')), 'Example');
    await tester.enterText(find.byKey(const Key('book-pages')), '100');

    await tester.ensureVisible(find.byKey(const Key('book-cancel')));
    await tester.tap(find.byKey(const Key('book-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Start a reading journal'), findsOneWidget);
    expect(await books.listBooks(), isEmpty);
  });

  testWidgets('groups Islamic, general and fiction books', (tester) async {
    final books = await _pumpJournal(tester);
    await _openJournal(tester);

    Future<void> add(String title, String pages, String category) async {
      await _openForm(tester);
      await tester.enterText(find.byKey(const Key('book-title')), title);
      await tester.enterText(find.byKey(const Key('book-pages')), pages);
      await tester.ensureVisible(find.byKey(Key('book-category-$category')));
      await tester.tap(find.byKey(Key('book-category-$category')));
      await tester.pump();
      await _save(tester);
    }

    await add('Riyad', '500', 'islamic');
    await add('History', '300', 'general');
    await add('Novel', '200', 'fiction');

    expect(find.text('Islamic'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Fiction'), findsOneWidget);
    expect(find.text('Pages: 500'), findsOneWidget);
    expect(await books.listBooks(), hasLength(3));
  });

  testWidgets('category choices expose selected semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpJournal(tester);
    await _openJournal(tester);
    await _openForm(tester);

    bool selected(String category) =>
        tester
            .getSemantics(find.byKey(Key('book-category-$category')))
            .flagsCollection
            .isSelected
            .toBoolOrNull() ??
        false;

    expect(selected('general'), isTrue);
    expect(selected('fiction'), isFalse);
    await tester.ensureVisible(find.byKey(const Key('book-category-fiction')));
    await tester.tap(find.byKey(const Key('book-category-fiction')));
    await tester.pump();
    expect(selected('fiction'), isTrue);
    expect(selected('general'), isFalse);
    semantics.dispose();
  });

  testWidgets('keeps a saved book when a later refresh would fail', (
    tester,
  ) async {
    final repository = _FailRefreshAfterCreateRepository();
    await _pumpJournal(tester, repository: repository);
    await _openJournal(tester);
    await _openForm(tester);
    await tester.enterText(find.byKey(const Key('book-title')), 'Example');
    await tester.enterText(find.byKey(const Key('book-pages')), '100');

    await _save(tester);

    expect(find.text('Could not save the book.'), findsNothing);
    expect(find.text('Example'), findsOneWidget);
    expect(find.text('Pages: 100'), findsOneWidget);
    expect(repository.created, 1);
  });

  testWidgets('keeps the form when saving fails', (tester) async {
    await _pumpJournal(tester, repository: _FailingSaveRepository());
    await _openJournal(tester);
    await _openForm(tester);
    await tester.enterText(find.byKey(const Key('book-title')), 'Example');
    await tester.enterText(find.byKey(const Key('book-pages')), '100');

    await _save(tester);

    expect(find.text('Could not save the book.'), findsOneWidget);
    expect(find.byKey(const Key('book-title')), findsOneWidget);
    expect(find.text('Example'), findsOneWidget);
  });

  testWidgets('retries a failed load', (tester) async {
    final repository = _FailOnceRepository();
    await _pumpJournal(tester, repository: repository);
    await _openJournal(tester);

    expect(find.text('Could not load the reading journal.'), findsOneWidget);
    expect(repository.loads, 1);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Start a reading journal'), findsOneWidget);
    expect(repository.loads, 2);
  });

  final labels = {
    'en': ('Reading journal', 'Add book', 'Enter a book title'),
    'ru': ('Дневник чтения', 'Добавить книгу', 'Введите название книги'),
    'uz': ('O‘qish kundaligi', 'Kitob qo‘shish', 'Kitob nomini kiriting'),
    'uz_Cyrl': ('Ўқиш кундалиги', 'Китоб қўшиш', 'Китоб номини киритинг'),
  };
  for (final locale in labels.keys) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme: 320x568 at text scale 2.0', (tester) async {
        await _pumpJournal(
          tester,
          locale: locale,
          theme: theme,
          size: const Size(320, 568),
          textScale: 2,
        );
        await _openJournal(tester);
        final (title, addBook, titleError) = labels[locale]!;
        expect(find.text(title), findsOneWidget);
        await _openForm(tester);
        expect(find.text(addBook), findsOneWidget);
        await _save(tester);
        expect(find.text(titleError), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
