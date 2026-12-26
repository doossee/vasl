# Navigation journeys design

`app/lib/ui/shell/shell_tab_controller.dart` exposes `selectedShellTabProvider`, a `Notifier<int>` for the selected tab, and `app/lib/ui/shell/tabs.dart` exposes `vaslTabIndex(destination)`. `VaslShell` reads and updates that provider for tab taps and widget destinations, so any screen can select a tab without rebuilding local shell state.

`app/lib/ui/home/widgets/home_screen.dart` shows a next-prayer card below the zikr summary. It watches `prayerTimetableProvider` and renders loading text (`homeNextPrayerLoading`), the next prayer name and 24-hour time in the city zone (`homeNextPrayer` key), a no-city or unavailable message, or a retryable error (`home-next-prayer-retry`). Tapping the card selects the Prayer tab through `selectedShellTabProvider`; the Zikr tab remains one tap away in the shell.

The existing journeys are verified without changing their screens: Prayer tab → Prayer journal → previous day → prayer row → mark selection (correction), and Home → habits calendar → planner timeline → activity row → activity details. Tests in `app/test/ui/shell/navigation_journeys_test.dart` use provider overrides, `MaterialLocalizations` and semantics for all four locales, both themes and 320 x 568 dp at text scale 2.0. `docs/testing/navigation-journeys.md` records checks and screenshots.
