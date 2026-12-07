# Fajr wake-up alarm design

## Product decision pending

[Pillars' public feature description](https://thepillarsapp.com/prayer-tracker-app) says the chosen wake-up time is relative to Fajr and updates with Fajr and sunrise. Its [FAQ](https://thepillarsapp.com/faqs) documents a slider and iPhone support. These sources do not specify the slider increments, defaults, or what happens when the chosen offset reaches sunrise. The Vasl reference walkthrough records smart alarms as unverified. Obtain a Vasl decision on the anchor, permitted offsets and sunrise boundary before finalizing the preview and timing scenarios.

## Integration

Read the confirmed city's timetable through the existing repository and use the injected clock for date rollover. Expose the preview, enabled state, and permission failure to #54 through a service interface and a Riverpod provider. Publish the fake and shared contract tests with the interface. Keep the wake-up alarm identity separate from the existing per-prayer reminders so cancellation cannot remove a Fajr prayer reminder.
