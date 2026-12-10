# Uzbekistan mosque timetable discovery

Issue [#44](https://github.com/doossee/vasl/issues/44) · Evidence checked 2026-12-10

## What the sources publish

Adhan marks the start of the prayer window. Iqama calls the congregation to begin. A mosque's posted congregation time represents its local schedule. A city prayer-start time applies to the city timetable, and a mosque listing establishes identity or location. Neither establishes when a particular congregation begins. Sunrise is a city timetable entry without an iqama. [Muslim Board prayer guidance](https://muslim.uz/uz/c/prayer) · [Praytime.uz source and congregation distinction](https://praytime.uz/?lng=uz&region_id2=)

| Source | Observed coverage and dates | Suitability |
| --- | --- | --- |
| Muslim Board city timetable and the regional snapshot used by #31 | The app includes Tashkent Board rows for 6 and 7 December 2026 and regional city rows for 14 mapped cities from 7 December 2026 to 7 December 2027. | Offline baseline for city prayer starts. The source has city and civil-date scope. [Snapshot attribution](../../app/assets/prayer/ATTRIBUTION.md) |
| Islom Ota mosque, Yashnobod, Tashkent | The mosque posts five congregation times in Tashkent local time. Its notice effective 4 December lists Dhuhr at 13:00. The next notice says it applies from 11 December. | Strongest inspected pilot reference. Use the actual notice and its effective dates for this mosque. The channel supplies human-readable posts and does not establish a supported data feed. [Dated notice](https://t.me/islomotavaqt/2392) · [Channel](https://t.me/s/islomotavaqt) |
| Islom Nuri mosque, Payariq district, Samarkand region | The district imam's channel posts mosque-specific weekly schedules. The 10–16 July 2026 notice names the mosque and lists Dhuhr at 13:00. | Evidence that a named mosque can publish a bounded schedule in another region. The inspected notice is historical. Confirm the meaning of each row and obtain a current dated notice before using the mosque as a pilot. [Dated notice](https://t.me/Mansurjondomla/2804) |
| Nasafziyo, Muslim Board's Qashqadaryo representation | The mosque-times page displays Qarshi city Dhuhr at 12:22 and a separate mosque table with Dhuhr at 13:00 in the captured 18 November 2026 page. The mosque table does not identify the mosque or give its effective period. The page date is in the site header. | Useful regional lead. Confirm the mosque identity, effective date range and publication process with the representation before using the table. [Mosque-times page](https://nasafziyo.uz/index.php?do=static&page=maszhid-namoz-vatlari) · [Regional channel](https://t.me/s/nasafziyo) |
| MAWAQIT | Registered mosques can publish their own times and iqama. Searches did not verify coverage for the Uzbek mosques above. The operator describes its API as private and offers a direct URL or an embeddable widget to mosques. | Coverage, reuse permission and a supported integration path would need confirmation before considering it as a provider. [Product](https://www.mawaqit.net/) · [Listing criteria](https://help.mawaqit.net/en/articles/11821571-why-can-t-i-find-my-mosque-on-mawaqit) · [API policy](https://help.mawaqit.net/en/articles/11991838-can-i-use-your-api) |

The audit found identifiable mosque notices in Tashkent and Samarkand. Qashqadaryo has a regional publishing lead. This sample cannot establish nationwide mosque coverage, publisher guarantees or permission to redistribute a schedule.

## Approved pilot source and fallback

Use the chosen mosque's own dated congregation announcement as the source for a manually entered schedule, starting with Islom Ota in Tashkent. Keep the entry on the phone. The person confirms the mosque, source reference, local time zone, civil date or effective range, and congregation times. If the source only gives an effective start, require the person to confirm the end from the mosque before treating the schedule as valid beyond that date. A corrected notice supersedes the applicable entry for the same mosque and date.

Use the existing #31 city timetable as the offline baseline. It already chooses between a complete Board row, a regional snapshot and the astronomical calculation according to the confirmed city, date and settings. Preserve the baseline's source label. For an absent, expired, unconfirmed or mismatched mosque row, show the city prayer start and mark the congregation time unavailable. If there is no confirmed city and the #31 timetable is unavailable, show that state. The mosque entry supplies a separately labelled congregation time and leaves the city next-prayer logic and reminders driven by #31.

## Evidence and candidate acceptance scenarios

The first evidence check compared the bundled Board Dhuhr for Tashkent on 2026-12-07 (740 minutes after local midnight) with the Islom Ota notice effective 2026-12-04 (780 minutes). The equality assertion failed as expected: `740 !== 780`. The observations can be repeated using the Tashkent city ID `1512569` in the [bundled snapshot](../../app/assets/prayer/uzbekistan-2026-2027.json) and the [mosque notice](https://t.me/islomotavaqt/2392).

The dates and times below are future test inputs. The confirmed validity range is fixture data.

| Scenario | Given | Expected |
| --- | --- | --- |
| Different prayer start and congregation times | Tashkent and Islom Ota selected on 2026-12-07. The Board Dhuhr is 12:20 and there are no prayer or reminder offsets. The person has confirmed the mosque's 13:00 Dhuhr for 2026-12-04 through 2026-12-10. | With the phone offline, display 12:20 as the city prayer start and 13:00 as the mosque's congregation time, with their respective sources. The city reminder still uses 12:20. |
| Expired congregation time | Same mosque on 2026-12-11, with the same confirmed entry and no replacement. The city Dhuhr fixture is 12:21. | Display 12:21 as the city prayer start and mark congregation time unavailable. |
| Missing congregation time | Same city and date on 2026-12-07. The confirmed mosque entry contains no Dhuhr time. | Display 12:20 as the city prayer start and mark congregation time unavailable. |
| Different mosque | On 2026-12-07 the person selects another Tashkent mosque. The only confirmed entry is Islom Ota's. | Display 12:20 as the city prayer start and mark congregation time unavailable for the selected mosque. |

## Decision and next step

On 2026-12-10 the requester approved Islom Ota's dated announcement as the source for a manually entered, offline pilot and the #31 city timetable as the fallback. Use the scenarios above to draft a dedicated OpenSpec change before starting the pilot implementation. The app design keeps mosque timetables out of v1 until that change is approved. If an automatic feed is pursued later, first obtain a named publisher's agreement on access, reuse, mosque identifiers, coverage, effective dates, updates and withdrawals. [App design §2 and §12](../superpowers/specs/2026-11-23-vasl-app-design.md)
