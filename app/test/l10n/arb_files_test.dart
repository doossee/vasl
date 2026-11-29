import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(String tag) {
  final arb =
      jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
          as Map<String, Object?>;
  return arb.keys.where((key) => !key.startsWith('@')).toSet();
}

void main() {
  group('Requirement: Every string in every language', () {
    final english = _keys('en');

    for (final tag in ['ru', 'uz', 'uz_Cyrl']) {
      test('$tag has the same keys as en', () {
        expect(_keys(tag), english);
      });
    }
  });
}
