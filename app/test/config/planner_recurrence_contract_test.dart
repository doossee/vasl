import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';

import '../../testing/fakes/fake_planner_recurrence_repository.dart';

void main() {
  test('recurrence provider supports the frontend fake', () {
    final fake = FakePlannerRecurrenceRepository();
    final container = ProviderContainer(
      overrides: [plannerRecurrenceRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    expect(container.read(plannerRecurrenceRepositoryProvider), same(fake));
  });
}
