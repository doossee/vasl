Closes #

<!-- Use "Part of #N" instead for a contract pull request, or when the founder still has to check the result. -->

## What changed

<!-- One or two sentences. Name the task group in openspec/changes/<change>/tasks.md. -->

## How I tested it

<!-- Paste the last lines of the test output. Firmware: the end of firmware/host-test/run.sh. -->

```
```

<!-- UI or hardware: add screenshots or a short video. -->

## Checklist

- [ ] Tests were written first and fail without this change
- [ ] `dart format .`, `flutter analyze` and `flutter test` pass (or `firmware/host-test/run.sh` ends with `ALL PASSED`)
- [ ] My boxes in `tasks.md` are ticked
- [ ] Interfaces match the change's `design.md`; layer rules from `docs/architecture.md` hold
- [ ] No new dependency or asset beyond the design; no threshold changes without recorded data
- [ ] No secrets, keystores or personal data; generated files regenerated, not edited
