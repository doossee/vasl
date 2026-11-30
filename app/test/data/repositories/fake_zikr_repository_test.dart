import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_zikr_repository.dart';
import 'zikr_repository_contract.dart';

void main() {
  late FakeZikrRepository repository;

  setUp(() => repository = FakeZikrRepository());
  tearDown(() => repository.close());

  zikrRepositoryContract(() => repository);
}
