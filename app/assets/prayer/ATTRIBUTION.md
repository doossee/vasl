# Uzbekistan prayer timetable snapshot

Captured December 7, 2026. The offline calendar covers December 7, 2026 through December 7, 2027 inclusive (366 civil dates for each mapped city). Values are minutes after local midnight in Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha order.

- **Regional snapshot.** [Namoz Vaqti JSON API documentation](https://namoz-vaqti.uz/?format=docs&lang=lotin). Each entry was obtained with `format=json`, `period=year` and the region key below. Each response had the expected region, 366 consecutive dates and six strictly ordered local times. Values are preserved as supplied, including the site's treatment of regional offsets. Namoz Vaqti publishes [the Committee's response about its source](https://namoz-vaqti.uz/din_ishlari_xulosa.php?lang=lotin).
- **Muslim Board rows.** [Muslim.uz](https://muslim.uz/uz), Tashkent on December 6 and 7, 2026. The dated readings and observed discrepancies are recorded on [#31](https://github.com/doossee/vasl/issues/31#issuecomment-7474898683) and in the [source decision](https://github.com/doossee/vasl/issues/31#issuecomment-7476247768). These complete rows take priority over the annual snapshot. There was no reproducible full-year Muslim.uz portal export to establish agreement with its timetable throughout the year.
- **Snapshot hash.** SHA-256 `21f8c68e2123d15794175abea225fcb8338f7e8eb484f3a6673cf6dc7262cdbf` before Git checkout line-ending conversion.

| GeoNames city ID | Region key |
| --- | --- |
| 601294 | nukus-shahri |
| 1215957 | termiz-shahri |
| 1216265 | samarqand-shahri |
| 1216311 | qarshi-shahri |
| 1217662 | buxoro-shahri |
| 1512473 | urganch-shahri |
| 1512524 | nurafshon |
| 1512569 | toshkent-shahri |
| 1513131 | navoiy-shahri |
| 1513157 | namangan-shahri |
| 1513886 | jizzax-shahri |
| 1513966 | guliston-shahri |
| 1514019 | fargona-shahri |
| 1514588 | andijon-shahri |

## Annual comparison

Hanafi Asr, the bundled GeoNames coordinates, and 366 distinct dates per city. Maximum absolute deviations in minutes against the chosen regional snapshot are listed in Fajr, sunrise, Dhuhr, Asr, Maghrib and Isha order.

| City | Muslim World League | Karachi |
| --- | --- | --- |
| Tashkent | 23, 1, 2, 1, 4, 14 | 23, 1, 2, 1, 4, 23 |
| Samarkand | 21, 1, 2, 1, 4, 13 | 21, 1, 2, 1, 4, 22 |
| Bukhara | 22, 1, 1, 1, 5, 13 | 22, 1, 1, 1, 5, 22 |

The default therefore uses the dated rows directly when available. The app still calculates for dates and cities without a bundled row and for explicit calculation overrides.
