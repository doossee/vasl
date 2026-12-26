## 1. Offline qibla backend (#78)

- [x] 1.1 Publish the contract, provider, fake and shared scenario tests for #63 and #88 in a contract PR.
- [x] 1.2 Implement offline bearing and guidance and run the same scenario suite against the implementation.
- [x] 1.3 Bind Android and iOS heading, test the channel and document platform verification.

## 2. Offline qibla screen — #63

- [x] 2.1 Add the Qibla tab and render the offline bearing from `qiblaProvider` overrides. With bearing 89.82° and no compass, show 89.82° and the unavailable-sensor message; with bearing 0° and heading 353°, show Turn 7° clockwise; with heading 7°, show Turn 7° counterclockwise; at heading 5° and 4°, show aligned and vibrate once per entry into alignment, not on repeated aligned readings; with an unreliable reading, show the figure-eight calibration hint while keeping the bearing; without a confirmed city, show the location-unavailable message and a Choose a city action that opens the city picker.
- [x] 2.2 Reopen the guidance stream when the confirmed city changes or the screen resumes, and cancel the subscription when leaving the tab. Show loading, retryable stream-error and empty-stream states, and a Qibla tips dialog explaining flat holding, refreshing the confirmed city and magnetic interference; expose the compass and bearing to screen readers with turn direction in degrees.
- [x] 2.3 Test strings and screen-reader semantics in `uz`, `uz_Cyrl`, `ru` and `en`; cover both themes and 320 x 568 dp at text scale 2.0.
- [x] 2.4 Verify the offline qibla states on an Android device or emulator and capture screenshots; keep physical compass alignment and interference checks as the recorded phone check.
