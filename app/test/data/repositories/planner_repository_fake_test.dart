import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_planner_repository.dart';
import 'planner_repository_contract.dart';

void main() {
  late FakePlannerRepository repository;
  setUp(() => repository = FakePlannerRepository());
  plannerRepositoryContract(() => repository);
}
