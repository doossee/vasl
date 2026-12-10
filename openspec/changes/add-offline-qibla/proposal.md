## Why

The phone and a future compass-capable ring need the same offline qibla azimuth. The phone also needs explicit compass states so sensor failure does not look like alignment.

## What Changes

- Calculate a true-north azimuth from the confirmed city.
- Expose phone calibration, availability and signed guidance through an overridable backend contract.

## Capabilities

### New Capabilities

- `offline-qibla`: Offline azimuth and phone compass guidance.

## Impact

Backend issue #78 provides contracts to #63 and #88. Phone UI and ring transport remain in those issues.
