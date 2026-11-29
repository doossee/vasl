import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/validation.dart';

void main() {
  group('Requirement: Custom zikr', () {
    test('an empty or whitespace-only phrase requires a phrase', () {
      expect(validatePhrase(''), 'phraseRequired');
      expect(validatePhrase('   '), 'phraseRequired');
    });

    test('Arabic and a 200-character phrase are accepted', () {
      expect(validatePhrase('سُبْحَانَ اللّٰهِ'), isNull);
      expect(validatePhrase('a' * 200), isNull);
    });

    test('invalid targets return the range error key', () {
      for (final raw in ['0', '-5', '100000', 'abc', '', '0x10', '1.5']) {
        expect(validateTarget(raw), 'targetRange', reason: raw);
      }
    });

    test('the inclusive valid bounds accept surrounding whitespace', () {
      expect(validateTarget('1'), isNull);
      expect(validateTarget(' 99999 '), isNull);
    });
  });
}
