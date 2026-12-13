# Backend delivery roadmap

One chat takes one eligible backend issue. Start at the top of the table on every new run. GitHub supplies current state, assignments, dependencies, active branches and PRs. The order below is a scheduling preference. A blocked row leaves independent work available farther down the table.

## Queue

This queue covers the 22 open backend issues assigned to sisharpchi on 2026-12-06. The final column identifies issues that can start when this issue's contract PR merges. It includes consumers owned by frontend and firmware.

| Order | GitHub issue | Area | Prerequisite | Contract unblocks |
|---:|---|---|---|---|
| 1 | [#71](https://github.com/doossee/vasl/issues/71) Reconcile and prepare the GitHub batch | Planning | None | — |
| 2 | [#73](https://github.com/doossee/vasl/issues/73) Provide offline city selection and location services | Prayer times | None | [#30](https://github.com/doossee/vasl/issues/30) |
| 3 | [#31](https://github.com/doossee/vasl/issues/31) Calculate and verify prayer times | Prayer times | [#73](https://github.com/doossee/vasl/issues/73) | [#32](https://github.com/doossee/vasl/issues/32), [#33](https://github.com/doossee/vasl/issues/33), [#34](https://github.com/doossee/vasl/issues/34) |
| 4 | [#52](https://github.com/doossee/vasl/issues/52) Keep local reminders accurate | Reminders | [#31](https://github.com/doossee/vasl/issues/31) | [#51](https://github.com/doossee/vasl/issues/51), [#55](https://github.com/doossee/vasl/issues/55) |
| 5 | [#53](https://github.com/doossee/vasl/issues/53) Verify full adhan on each OS | Device verification | [#52](https://github.com/doossee/vasl/issues/52) | — |
| 6 | [#80](https://github.com/doossee/vasl/issues/80) Schedule and cancel the Fajr alarm | Reminders | [#31](https://github.com/doossee/vasl/issues/31), [#52](https://github.com/doossee/vasl/issues/52) | [#54](https://github.com/doossee/vasl/issues/54) |
| 7 | [#79](https://github.com/doossee/vasl/issues/79) Publish timetable snapshots for system widgets | Widgets | [#31](https://github.com/doossee/vasl/issues/31) | [#64](https://github.com/doossee/vasl/issues/64), [#65](https://github.com/doossee/vasl/issues/65) |
| 8 | [#74](https://github.com/doossee/vasl/issues/74) Persist prayer records, exemptions and fasting balances | Prayer journal | None | [#46](https://github.com/doossee/vasl/issues/46), [#47](https://github.com/doossee/vasl/issues/47), [#48](https://github.com/doossee/vasl/issues/48), [#49](https://github.com/doossee/vasl/issues/49), [#50](https://github.com/doossee/vasl/issues/50) |
| 9 | [#75](https://github.com/doossee/vasl/issues/75) Store planner activities and resolve prayer intervals | Planner | [#31](https://github.com/doossee/vasl/issues/31) | [#56](https://github.com/doossee/vasl/issues/56), [#57](https://github.com/doossee/vasl/issues/57), [#60](https://github.com/doossee/vasl/issues/60), [#62](https://github.com/doossee/vasl/issues/62) |
| 10 | [#76](https://github.com/doossee/vasl/issues/76) Expand recurring activities and preview occurrences | Planner | [#75](https://github.com/doossee/vasl/issues/75) | [#58](https://github.com/doossee/vasl/issues/58), [#61](https://github.com/doossee/vasl/issues/61) |
| 11 | [#91](https://github.com/doossee/vasl/issues/91) Aggregate habit history and life-area statistics | Analytics | [#75](https://github.com/doossee/vasl/issues/75), [#76](https://github.com/doossee/vasl/issues/76) | [#35](https://github.com/doossee/vasl/issues/35), [#36](https://github.com/doossee/vasl/issues/36), [#37](https://github.com/doossee/vasl/issues/37), [#38](https://github.com/doossee/vasl/issues/38), [#39](https://github.com/doossee/vasl/issues/39) |
| 12 | [#77](https://github.com/doossee/vasl/issues/77) Persist books and validate page progress | Reading journal | None | [#67](https://github.com/doossee/vasl/issues/67), [#68](https://github.com/doossee/vasl/issues/68) |
| 13 | [#78](https://github.com/doossee/vasl/issues/78) Provide offline qibla bearing and sensor state | Qibla | [#73](https://github.com/doossee/vasl/issues/73) | [#63](https://github.com/doossee/vasl/issues/63), [#88](https://github.com/doossee/vasl/issues/88) |
| 14 | [#81](https://github.com/doossee/vasl/issues/81) Connect the app to the ring and recover the BLE session | Ring connection | [#16](https://github.com/doossee/vasl/issues/16) | [#82](https://github.com/doossee/vasl/issues/82), [#84](https://github.com/doossee/vasl/issues/84), [#85](https://github.com/doossee/vasl/issues/85), [#86](https://github.com/doossee/vasl/issues/86), [#88](https://github.com/doossee/vasl/issues/88) |
| 15 | [#84](https://github.com/doossee/vasl/issues/84) Feed ring events into the zikr session | Ring zikr | contract PR of [#81](https://github.com/doossee/vasl/issues/81), [#7](https://github.com/doossee/vasl/issues/7) | — |
| 16 | [#85](https://github.com/doossee/vasl/issues/85) Synchronize prayer times and haptic preferences over BLE | Ring reminders | contract PR of [#81](https://github.com/doossee/vasl/issues/81), [#31](https://github.com/doossee/vasl/issues/31) | [#92](https://github.com/doossee/vasl/issues/92), [#93](https://github.com/doossee/vasl/issues/93) |
| 17 | [#86](https://github.com/doossee/vasl/issues/86) Synchronize ring feedback settings and quiet mode | Ring feedback | contract PR of [#81](https://github.com/doossee/vasl/issues/81) | [#87](https://github.com/doossee/vasl/issues/87), [#93](https://github.com/doossee/vasl/issues/93) |
| 18 | [#88](https://github.com/doossee/vasl/issues/88) Send the calculated qibla bearing to a capable ring | Ring qibla | contract PR of [#81](https://github.com/doossee/vasl/issues/81), contract PR of [#78](https://github.com/doossee/vasl/issues/78) | [#89](https://github.com/doossee/vasl/issues/89) |
| 19 | [#44](https://github.com/doossee/vasl/issues/44) Follow a mosque timetable | Discovery | [#31](https://github.com/doossee/vasl/issues/31) | — |
| 20 | [#41](https://github.com/doossee/vasl/issues/41) Assess account entry points | Discovery | [#70](https://github.com/doossee/vasl/issues/70) | — |
| 21 | [#45](https://github.com/doossee/vasl/issues/45) Configure prayer-linked app blocking | Discovery | [#70](https://github.com/doossee/vasl/issues/70) | — |
| 22 | [#66](https://github.com/doossee/vasl/issues/66) Assess Apple Watch companion | Discovery | [#70](https://github.com/doossee/vasl/issues/70) | — |

## Choosing work

1. Refresh [open backend issues](https://github.com/doossee/vasl/issues?q=is%3Aissue+is%3Aopen+label%3Abackend+assignee%3Asisharpchi), open PRs, issue comments and remote branches. Check the current issue body each time. If new backend issues appear, apply their actual dependencies and owner and report the queue change.
2. An ordinary prerequisite is satisfied by its completed deliverable. For a contract prerequisite, verify the contract PR merged into master and the agreed interface and fake are present there. The producer issue can still be open. A closed-as-unplanned issue requires checking the replacement deliverable.
3. At the audit date, #71 has no issue prerequisite and is the first candidate. Review its current scope and complete its planning deliverables. For each implementation issue, reuse its OpenSpec change and group or prepare the missing change and exact test scenarios in the same chat before coding. Treat a missing OpenSpec file as part of the issue. Discovery tasks produce evidence and decisions under their issue criteria.
4. The ring connection starts after hardware #16. #84 also uses the completed zikr controller from #7. Discovery issues #41, #45 and #66 wait for the frontend evidence from #70. Check those issues live. At selection time an unmet dependency or unavailable device can leave the next independent issue eligible. Once you claim an issue, ask a concise question only when a real decision, device result or permission blocks progress.
5. Once claimed, keep that issue across replies, CI retries and its contract and implementation PRs. A final founder/device check may intentionally leave an issue open. Follow its own completion criteria and identify the outstanding action.

Use the [one-chat prompt](backend-chat-prompt.md). Ownership and implementation rules are in [architecture](../architecture.md), [testing](../engineering/testing.md) and [git and releases](../engineering/git-and-releases.md).
