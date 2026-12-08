## 1. Planner storage and intervals (#75, sisharpchi)

- [x] 1.1 Write the contract tests first, then publish the repository and timeline interfaces, providers and reusable fakes.
- [ ] 1.2 Run the shared repository tests against Drift. Verify local create, edit, completion, cancellation, reopen and migration from existing databases.
- [ ] 1.3 Test exact Maghrib, civil midnight, travel and an unavailable timetable before implementing the timeline service.

## 2. Timeline (#56, NodirbekXaydarov)

- [ ] 2.1 Test that activities and the active interval follow the selected sunset-to-sunset day, then render them.

## 3. One-off activity editor (#57, NodirbekXaydarov)

- [ ] 3.1 Test add, edit, complete, reopen and remove with a provider override, then implement the editor flow.

## 4. Prayer-relative quick entry (#60, NodirbekXaydarov)

- [ ] 4.1 Test that the selected prayer and unsaved fields survive opening the editor and cancellation leaves storage unchanged, then implement the flow.

## 5. Date navigation (#62, NodirbekXaydarov)

- [ ] 5.1 Test changing dates and returning to Today with synthetic Maghrib boundaries, then implement month navigation.
