import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_repository.dart';

const _prayerCountdownChannel = MethodChannel('uz.vasl.app/prayer_countdown');

class SettingsRepositoryPrefs implements SettingsRepository {
  static const _themeModeKey = 'settings.themeMode';
  static const _localeTagKey = 'settings.localeTag';

  @override
  Future<StoredSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return StoredSettings(
      themeMode: prefs.getString(_themeModeKey) ?? 'system',
      localeTag: prefs.getString(_localeTagKey),
    );
  }

  @override
  Future<void> save(StoredSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, settings.themeMode);
    final localeTag = settings.localeTag;
    if (localeTag == null) {
      await prefs.remove(_localeTagKey);
    } else {
      await prefs.setString(_localeTagKey, localeTag);
    }
    try {
      await _prayerCountdownChannel.invokeMethod<void>('refresh');
    } on MissingPluginException {
      // The countdown notification is Android-only; tests and other platforms
      // have no native handler.
    }
  }
}
