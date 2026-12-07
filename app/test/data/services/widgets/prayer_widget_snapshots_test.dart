import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';

import '../../../../testing/fakes/fake_prayer_widget_snapshots.dart';
import 'prayer_widget_snapshots_contract.dart';

void main() {
  group('Fake widget snapshot contract', () {
    prayerWidgetSnapshotsContract(
      (clock, load) => FakePrayerWidgetSnapshots(clock: clock, load: load),
    );
  });

  test('the snapshot provider accepts a frontend fake', () {
    final fake = FakePrayerWidgetSnapshots(
      clock: () => widgetDay,
      load: () async => null,
    );
    final container = ProviderContainer(
      overrides: [prayerWidgetSnapshotsProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    expect(container.read(prayerWidgetSnapshotsProvider), same(fake));
  });
}
