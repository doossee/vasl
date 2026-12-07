import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';

import '../../../testing/fakes/fake_prayer_reminders.dart';
import 'prayer_reminders_contract.dart';

void main() {
  prayerRemindersContract(() {
    final fake = FakePrayerReminders(currentStatus: restrictedAndroid);
    final container = ProviderContainer(
      overrides: [prayerRemindersProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    return container.read(prayerRemindersProvider);
  });

  test('opens exact alarm settings through the service override', () async {
    final fake = FakePrayerReminders(currentStatus: restrictedAndroid);
    final container = ProviderContainer(
      overrides: [prayerRemindersProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    await container
        .read(prayerRemindersProvider)
        .openSettings(PrayerReminderRecovery.exactAlarms);

    expect(fake.lastRecovery, PrayerReminderRecovery.exactAlarms);
  });

  test('preview subtracts the lead time from the prayer instant', () {
    expect(
      fajrPreference.triggerFor(DateTime.utc(2026, 12, 7, 0, 30)),
      DateTime.utc(2026, 12, 7, 0, 20),
    );
  });
}
