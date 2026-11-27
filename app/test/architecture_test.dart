import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _directives = RegExp(
  r'^\s*(?:import|export)\s+((?:"[^"]+"|'
  r"'[^']+')[^;]*);",
  multiLine: true,
);
final _uriLiterals = RegExp(r'''['"]([^'"]+)['"]''');
final _platformPackages = RegExp(
  r'^package:(?:drift|drift_flutter|shared_preferences|vibration)/',
);
final _domainDependencies = RegExp(
  r'^(?:dart:ui$|package:(?:flutter|flutter_riverpod)/|'
  r'lib/(?:data|ui|config)/)',
);
final _uiImplementations = RegExp(
  r'^lib/data/database/|_(?:drift|prefs|vibration)\.dart$',
);

void main() {
  final lib = Directory('lib').absolute;
  final libPath = lib.uri.path;
  final layers = <String, bool Function(String)>{
    'domain': (target) =>
        _domainDependencies.hasMatch(target) ||
        _platformPackages.hasMatch(target),
    'data': (target) => target.startsWith('lib/ui/'),
    'ui': (target) =>
        _platformPackages.hasMatch(target) ||
        _uiImplementations.hasMatch(target),
  };

  for (final MapEntry(key: layer, value: isForbidden) in layers.entries) {
    test('$layer respects layer boundaries', () {
      final violations = <String>[];
      final folder = Directory.fromUri(lib.uri.resolve('$layer/'));

      for (final file in folder.listSync(recursive: true, followLinks: false)) {
        if (file is! File || !file.path.endsWith('.dart')) {
          continue;
        }

        final source = 'lib/${file.uri.path.substring(libPath.length)}';
        final contents = file.readAsStringSync();
        for (final directive in _directives.allMatches(contents)) {
          for (final literal in _uriLiterals.allMatches(directive[1]!)) {
            final importedUri = literal[1]!;
            final target = _dependencyPath(importedUri, file, libPath);
            if (isForbidden(target)) {
              violations.add('$source -> $importedUri');
            }
          }
        }
      }

      expect(violations..sort(), isEmpty);
    });
  }
}

String _dependencyPath(String reference, File source, String libPath) {
  final uri = Uri.parse(reference);
  if (uri.isScheme('package') && uri.path.startsWith('vasl/')) {
    return 'lib/${uri.path.substring('vasl/'.length)}';
  }
  if (uri.hasScheme) {
    return reference;
  }

  final path = source.uri.resolveUri(uri).path;
  return path.startsWith(libPath)
      ? 'lib/${path.substring(libPath.length)}'
      : path;
}
