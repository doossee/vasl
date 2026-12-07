## 1. Offline prayer timetable backend — #31 (sisharpchi)

- [x] 1.1 Publish the timetable interface, Riverpod provider, configurable fake and contract tests for #32, #33 and #34 in a separate contract PR.
- [x] 1.2 Implement offline timetable lookup for the confirmed city, calculation settings, persistence, local dates, and next prayer. Run the shared contract cases against production.
- [ ] 1.3 Verify the default against dated official tables for Tashkent and two or three other cities throughout the year. If it does not meet app design §9, implement and verify the offline regional fallback.
- [x] 1.4 Implement and test Hijri conversion, rollover and ±1 day correction using the documented calendar convention and boundary fixtures.
- [x] 1.5 Record the published Fatwa Center night boundaries and the locally sourced Duha estimate, then implement and test them.
