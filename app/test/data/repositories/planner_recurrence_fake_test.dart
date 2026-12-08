import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_planner_recurrence_repository.dart';
import 'planner_recurrence_contract.dart';

void main() {
  group('in-memory recurrence', () {
    plannerRecurrenceContract(
      () async => FakePlannerRecurrenceRepository(),
      (repository) async => repository,
    );
  });
}
