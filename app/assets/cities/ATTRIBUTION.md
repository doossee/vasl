# Offline city data

The bundled city data is derived from [GeoNames](https://www.geonames.org/) and licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). The bundled copy filters and combines the source rows, retains selected fields, and converts them to JSON. GeoNames supplies the underlying data as-is.

Snapshot downloaded 2026-12-07. Input files and SHA-256 hashes:

| Source | SHA-256 |
| --- | --- |
| [cities15000.zip](https://download.geonames.org/export/dump/cities15000.zip) | `a5ba722403370455529583fb7c92444cb53a033a2355cb43c491731b2bcb3cea` |
| [UZ.zip](https://download.geonames.org/export/dump/UZ.zip) | `116d96825253663f541868dcae8a53f35e88c935a3e704c34d70f5f179ae988f` |
| [timeZones.txt](https://download.geonames.org/export/dump/timeZones.txt) | `efa95af085ea8a6d41f876c64649f6e38feda01b1e6f612d5765067f50114de2` |

Unzip the archives and pass the extracted files and the time-zone list to the importer from `app/`:

```sh
dart run tool/import_prayer_cities.dart cities15000.txt UZ.txt timeZones.txt assets/cities/prayer_cities.json
```

The importer uses the worldwide city file and fills gaps with Uzbekistan's capital and administrative seats through the fourth level. It keeps the worldwide row when both files contain an ID, omits invalid coordinates and unknown time zones, and orders output by city ID. The app uses the bundled snapshot directly.
