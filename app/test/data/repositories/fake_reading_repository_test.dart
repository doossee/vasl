import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_reading_repository.dart';
import 'reading_repository_contract.dart';

void main() {
  late FakeReadingRepository repository;

  setUp(() => repository = FakeReadingRepository());

  readingRepositoryContract(() => repository);
}
