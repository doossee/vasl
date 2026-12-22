# Verify one-off planner activities (#57)

With a confirmed prayer city, open **Home → Habits → Day planner**.

| Flow | What to check |
|---|---|
| Add | Choose **Add activity**. Enter a title, a positive duration and a life area. Choose a fixed local clock time, or pick one of the five prayers and enter a signed offset in minutes. Save and find the activity under its prayer interval if its start falls within the open day. The editor uses the current civil date in the confirmed city at entry. |
| Detail | Tap the activity. Verify the date, scheduling mode, resolved local start, duration, life area and completion. If the timetable lacks its prayer anchor, the activity appears separately and cannot be marked complete until its start resolves. |
| Edit | Open **Edit activity**. Existing values are prefilled. Change the duration from 20 to 30 minutes and save; the details should show 30 minutes. Cancel a second edit and check that the saved values are unchanged. |
| Complete and reopen | Mark the activity complete. Reopen it and check that it is no longer completed. |
| Remove | Choose **Remove activity**, cancel the confirmation, and check that the activity remains. Confirm removal the second time and check that the timeline no longer lists it. |

## Confirmed city changes

A pending fixed-time activity keeps its stored civil date and wall-clock time in the new city's timezone. A pending prayer-relative activity keeps its anchor date, prayer and offset; its start is recalculated using the new city's timetable. The app does not substitute a different prayer when the anchor is missing. A completed activity retains its resolved start instant until reopened. An unconfirmed travel suggestion changes nothing.

In the December 8, 2026 fixture, a move from UTC+05:00 (Dhuhr at 12:20) to UTC+04:00 (Dhuhr at 12:40) moves a fixed 09:00 start to 05:00 UTC and a start 15 minutes after Dhuhr to 08:55 UTC. A completed 09:30 UTC start remains 09:30 UTC. The timeline service tests cover these exact values.

## Automated verification

From `app/`:

```sh
flutter test test/ui/habits/widgets/planner_timeline_test.dart test/data/services/planner_timeline_local_test.dart
flutter test integration_test/planner_timeline_device_test.dart -d <android-device-id>
flutter drive --driver=test_driver/planner_screenshot_driver.dart --target=integration_test/planner_timeline_device_test.dart -d <android-device-id> --dart-define=VASL_PLANNER_SCREENSHOTS=true
```

The driver saves `57-activity-details.png` and `57-activity-editor.png` under `app/build/planner-screenshots/` by default. The original lifecycle widget test first failed at the missing planner Add activity action. Prayer-interval quick entry, recurrence and date browsing are outside this issue.

## Verification record

```text
Formatter: Formatted 237 files (0 changed).
Analyzer: No issues found!
Focused Flutter suite: +16: All tests passed!
Full Flutter suite: +510: All tests passed!
Android emulator drive: All tests passed.
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

The Android emulator run captured both screenshots. iOS compilation and device checks were not run on the Windows host.
