import 'package:vasl/data/repositories/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.stored = const StoredSettings()]);

  StoredSettings stored;

  @override
  Future<StoredSettings> load() async => stored;

  @override
  Future<void> save(StoredSettings settings) async {
    stored = settings;
  }
}
