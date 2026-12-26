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

class _FailingProgressRepository extends FakeReadingRepository {
  bool failAdvance = false;
  bool failCorrect = false;
  bool failList = false;

  @override
  Future<List<ReadingBook>> listBooks() async {
    if (failList) throw StateError('unreadable');
    return super.listBooks();
  }

  @override
  Future<ReadingBook> advance(int id, ReadingIncrement increment) async {
    if (failAdvance) throw StateError('disk full');
    return super.advance(id, increment);
  }

  @override
  Future<ReadingBook> correctPage(int id, int page) async {
    if (failCorrect) throw StateError('disk full');
    return super.correctPage(id, page);
  }
}

Future<FakeReadingRepository> _pumpApp(
  WidgetTester tester, {
  FakeReadingRepository? repository,
  List<ReadingBookDraft> seed = const [],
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
  for (final draft in seed) {
    await books.create(draft);
  }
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

Future<void> _openBook(WidgetTester tester, {int id = 1}) async {
  await tester.tap(find.byKey(const Key('open-reading')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('reading-book-$id')));
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

const _example = ReadingBookDraft(
  title: 'Example',
  totalPages: 100,
  category: ReadingCategory.general,
);

void main() {
  testWidgets('shows page, total, percentage and shortcuts at page zero', (
    tester,
  ) async {
    await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);

    expect(find.text('Example'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Page 0 of 100'), findsOneWidget);
    expect(find.byKey(const Key('reading-advance-1')), findsOneWidget);
    expect(find.byKey(const Key('reading-advance-5')), findsOneWidget);
    expect(find.byKey(const Key('reading-advance-10')), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
  });

  testWidgets('advances by 1, 5 and 10 through the shortcuts', (tester) async {
    final books = await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);

    await _press(tester, 'reading-advance-1');
    expect(find.text('1%'), findsOneWidget);
    expect(find.text('Page 1 of 100'), findsOneWidget);
    await _press(tester, 'reading-advance-5');
    expect(find.text('6%'), findsOneWidget);
    await _press(tester, 'reading-advance-10');
    expect(find.text('16%'), findsOneWidget);
    expect(find.text('Page 16 of 100'), findsOneWidget);
    expect((await books.listBooks()).single.currentPage, 16);
  });

  testWidgets('caps near the last page and shows completion', (tester) async {
    final books = await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);

    await tester.enterText(find.byKey(const Key('reading-correct-page')), '97');
    await _press(tester, 'reading-correct-save');
    expect(find.text('Page 97 of 100'), findsOneWidget);

    await _press(tester, 'reading-advance-10');

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Page 100 of 100'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('reading-advance-1')))
          .onPressed,
      isNull,
    );
    expect((await books.listBooks()).single.isComplete, isTrue);
  });

  testWidgets('corrects a completed book and validates correction bounds', (
    tester,
  ) async {
    final books = await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);
    await tester.enterText(
      find.byKey(const Key('reading-correct-page')),
      '100',
    );
    await _press(tester, 'reading-correct-save');
    expect(find.text('Completed'), findsOneWidget);

    for (final value in ['-1', '101', '', 'abc']) {
      await tester.enterText(
        find.byKey(const Key('reading-correct-page')),
        value,
      );
      await _press(tester, 'reading-correct-save');
      expect(
        find.text('Enter a page from 0 to 100'),
        findsOneWidget,
        reason: value,
      );
      expect(find.text('Page 100 of 100'), findsOneWidget);
    }

    await tester.enterText(find.byKey(const Key('reading-correct-page')), '96');
    await _press(tester, 'reading-correct-save');
    expect(find.text('96%'), findsOneWidget);
    expect(find.text('Page 96 of 100'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect((await books.listBooks()).single.currentPage, 96);

    await tester.enterText(find.byKey(const Key('reading-correct-page')), '0');
    await _press(tester, 'reading-correct-save');
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Page 0 of 100'), findsOneWidget);
  });

  testWidgets('keeps the saved page after closing and reopening the book', (
    tester,
  ) async {
    final books = await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);
    await _press(tester, 'reading-advance-10');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Page 10 of 100'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reading-book-1')));
    await tester.pumpAndSettle();
    expect(find.text('10%'), findsOneWidget);
    expect(find.text('Page 10 of 100'), findsOneWidget);
    expect((await books.listBooks()).single.currentPage, 10);
  });

  testWidgets('shows save failures without changing the page', (tester) async {
    final repository = _FailingProgressRepository();
    await _pumpApp(tester, repository: repository, seed: [_example]);
    await _openBook(tester);

    repository.failAdvance = true;
    await _press(tester, 'reading-advance-5');
    expect(find.text('Could not save your progress.'), findsOneWidget);
    expect(find.text('Page 0 of 100'), findsOneWidget);

    repository.failAdvance = false;
    repository.failCorrect = true;
    await tester.enterText(find.byKey(const Key('reading-correct-page')), '50');
    await _press(tester, 'reading-correct-save');
    expect(find.text('Could not save your progress.'), findsOneWidget);
    expect(find.text('Page 0 of 100'), findsOneWidget);
  });

  testWidgets('retries loading the book after a failure', (tester) async {
    final repository = _FailingProgressRepository();
    await _pumpApp(tester, repository: repository, seed: [_example]);
    await tester.tap(find.byKey(const Key('open-reading')));
    await tester.pumpAndSettle();
    repository.failList = true;
    await tester.tap(find.byKey(const Key('reading-book-1')));
    await tester.pumpAndSettle();

    expect(find.text('Could not load the book.'), findsOneWidget);
    repository.failList = false;
    await tester.tap(find.byKey(const Key('reading-progress-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Page 0 of 100'), findsOneWidget);
  });

  testWidgets('exposes progress and shortcut semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, seed: [_example]);
    await _openBook(tester);

    expect(
      find.bySemanticsLabel('Page 0 of 100, 0% complete.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('+5'), findsOneWidget);
    semantics.dispose();
  });

  final labels = {
    'en': ('Page 0 of 100', 'Current page', 'Completed'),
    'ru': ('Страница 0 из 100', 'Текущая страница', 'Прочитано'),
    'uz': ('100 sahifadan 0-sahifa', 'Joriy sahifa', 'O‘qib bo‘lindi'),
    'uz_Cyrl': ('100 саҳифадан 0-саҳифа', 'Жорий саҳифа', 'Ўқиб бўлинди'),
  };
  for (final locale in labels.keys) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme progress: 320x568 at text scale 2.0', (
        tester,
      ) async {
        final book = ReadingBookDraft(
          title: 'Example',
          totalPages: 100,
          category: ReadingCategory.general,
        );
        await _pumpApp(
          tester,
          seed: [book],
          locale: locale,
          theme: theme,
          size: const Size(320, 568),
          textScale: 2,
        );
        await _openBook(tester);
        final (pageLabel, correctionLabel, _) = labels[locale]!;
        expect(find.text(pageLabel), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const Key('reading-correct-save')),
        );
        await tester.pumpAndSettle();
        expect(find.text(correctionLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
