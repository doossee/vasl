import '../../../testing/fakes/fake_fajr_alarm.dart';
import 'fajr_alarm_contract.dart';

void main() {
  fajrAlarmContract((clock, windows) {
    final fake = FakeFajrAlarm(clock: clock, windows: windows);
    return (
      service: fake,
      pending: () => fake.pending,
      scheduleCount: () => fake.scheduleCount,
      setBlock: (block) => fake.block = block,
    );
  });
}
