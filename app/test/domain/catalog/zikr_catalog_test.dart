import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';

Iterable<ZikrPhrase> _phrases(Iterable<ZikrSequence> sequences) => sequences
    .expand((sequence) => sequence.stages.map((stage) => stage.phrase));

void main() {
  group('Requirement: Ready-made zikrs', () {
    test('After prayer contains the correct phrases and targets', () {
      final afterPrayer = zikrCatalog.singleWhere(
        (sequence) => sequence.id == 'after_prayer',
      );
      expect(afterPrayer.nameFor('en'), 'After prayer');
      expect(afterPrayer.targets, [33, 33, 34]);
      expect(_phrases([afterPrayer]).map((phrase) => phrase.arabic), [
        'سُبْحَانَ اللّٰهِ',
        'الْحَمْدُ لِلّٰهِ',
        'اللّٰهُ أَكْبَرُ',
      ]);
    });

    test('the two single-stage zikrs each have a target of 100', () {
      final singles = zikrCatalog.where(
        (sequence) => sequence.stages.length == 1,
      );
      expect(singles.map((sequence) => sequence.targets.single), [100, 100]);
      expect(_phrases(singles).map((phrase) => phrase.arabic), [
        'لَا إِلٰهَ إِلَّا اللّٰهُ',
        'أَسْتَغْفِرُ اللّٰهَ',
      ]);
    });

    test(
      'all catalog names and phrases have content in all four languages',
      () {
        const locales = ['uz', 'uz_Cyrl', 'ru', 'en'];
        expect(zikrCatalog, hasLength(3));
        for (final sequence in zikrCatalog) {
          for (final locale in locales) {
            expect(sequence.name[locale], isNotEmpty, reason: sequence.id);
          }
        }
        final phrases = _phrases(zikrCatalog);
        expect(phrases, hasLength(5));
        for (final phrase in phrases) {
          expect(phrase.arabic, isNotEmpty, reason: phrase.id);
          for (final locale in locales) {
            expect(phrase.translit[locale], isNotEmpty, reason: phrase.id);
            expect(phrase.meaning[locale], isNotEmpty, reason: phrase.id);
          }
        }
      },
    );
  });

  group('Requirement: Unreviewed texts stay hidden', () {
    test('normal builds show all three reviewed sequences', () {
      final visible = visibleCatalog(showDrafts: false);
      expect(visible, orderedEquals(zikrCatalog));
      expect(visible, hasLength(3));
      expect(_phrases(visible).every((phrase) => phrase.reviewed), isTrue);
    });

    test('draft-enabled builds expose all three reviewed sequences', () {
      final visible = visibleCatalog(showDrafts: true);
      expect(visible, orderedEquals(zikrCatalog));
      expect(visible, hasLength(3));
      expect(_phrases(visible).every((phrase) => phrase.reviewed), isTrue);
    });

    test('a saved snapshot with any unreviewed stage is hidden', () {
      const approved = ZikrStage(
        target: 33,
        phrase: ZikrPhrase(
          id: 'approved',
          translit: {},
          meaning: {},
          reviewed: true,
        ),
      );
      const unreviewed = ZikrStage(
        target: 34,
        phrase: ZikrPhrase(
          id: 'unreviewed',
          translit: {},
          meaning: {},
          reviewed: false,
        ),
      );
      const approvedOnly = ZikrSequence(
        id: 'approved',
        name: {},
        stages: [approved],
      );
      const mixed = ZikrSequence(
        id: 'mixed',
        name: {},
        stages: [approved, unreviewed],
      );

      expect(isSequenceVisible(approvedOnly, showDrafts: false), isTrue);
      expect(isSequenceVisible(mixed, showDrafts: false), isFalse);
      expect(isSequenceVisible(mixed, showDrafts: true), isTrue);
    });

    test('the build-time flag selects the right catalog', () {
      const draftsEnabled =
          String.fromEnvironment('VASL_SHOW_DRAFTS') == 'true';
      expect(showDrafts, draftsEnabled);
      expect(
        visibleCatalog(showDrafts: showDrafts),
        orderedEquals(zikrCatalog),
      );
    });
  });
}
