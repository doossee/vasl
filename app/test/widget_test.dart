import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';

import '../testing/fakes/fake_settings_repository.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
        ],
        child: const VaslApp(),
      ),
    );

    expect(find.text('vasl'), findsOneWidget);
  });
}
