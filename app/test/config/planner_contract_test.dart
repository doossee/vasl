import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../testing/fakes/fake_planner_repository.dart';
import '../../testing/fakes/fake_planner_timeline.dart';

void main() {
  test('planner providers allow local scenario overrides', () async {
    final date = DateTime.utc(2026, 12, 8);
    final interval = (
      prayer: PrayerTime.maghrib,
      start: DateTime.utc(2026, 12, 8, 12),
      end: DateTime.utc(2026, 12, 8, 13, 20),
    );
    final repository = FakePlannerRepository();
    final timeline = FakePlannerTimeline(
      todayDate: date,
      days: {
        date: (
          date: date,
          intervals: [interval],
          activeInterval: interval,
          activities: [],
          unresolved: [],
        ),
      },
    );
    final container = ProviderContainer(
      overrides: [
        plannerRepositoryProvider.overrideWithValue(repository),
        plannerTimelineProvider.overrideWithValue(timeline),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(plannerRepositoryProvider), same(repository));
    final overridden = container.read(plannerTimelineProvider);
    expect(await overridden.today(), date);
    expect((await overridden.load(date))?.activeInterval, interval);
  });
}
