class StoredSettings {
  const StoredSettings({this.themeMode = 'system', this.localeTag});

  final String themeMode;
  final String? localeTag;

  @override
  bool operator ==(Object other) =>
      other is StoredSettings &&
      other.themeMode == themeMode &&
      other.localeTag == localeTag;

  @override
  int get hashCode => Object.hash(themeMode, localeTag);

  @override
  String toString() =>
      'StoredSettings(themeMode: $themeMode, localeTag: $localeTag)';
}

abstract interface class SettingsRepository {
  Future<StoredSettings> load();

  Future<void> save(StoredSettings settings);
}
