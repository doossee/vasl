# Add the offline prayer timetable

## Why

The selected city from #73 gives Vasl coordinates and a time zone. The app needs a single offline timetable for today, nearby dates and the next obligatory prayer before #32–#34 can build their screens.

## What changes

- Publish a timetable repository, Riverpod provider, and configurable fake for #32–#34.
- Calculate six daily entries locally, with Hanafi Asr as the default, selectable methods and manual adjustments. Verify the Uzbekistan default against the Muslim Board's official timetable.
- Supply the selected city's civil date, the corrected Hijri date, and additional worship times once the applicable religious boundaries are reviewed.

## Scope

Backend #31 only. Screens, notification scheduling, mosque timetables, network access and releases are outside the change. See app design §9 and product SPEC §3.2 and §7.
