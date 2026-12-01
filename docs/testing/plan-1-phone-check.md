# Plan 1 Android phone check

Use the debug APK built with `VASL_SHOW_DRAFTS=true`. Run the check on your Android phone with a fresh round. In Settings, choose English if you want the labels below to match the screen.

| Step | Action | Expected result |
| --- | --- | --- |
| 1 | Install the debug APK and open Vasl. | Home opens and shows that the ring is not connected. |
| 2 | Open **Zikr** and select **After prayer**. | The first phrase appears at **0 of 33**. |
| 3 | Touch the counting area 33 times. Pause briefly between touches so you can feel the feedback. | The first 32 touches give short vibrations. The 33rd gives a longer vibration and opens the second phrase at **0 of 33**. The total is **33**. |
| 4 | Open Android's recent apps, swipe Vasl away, then launch it again and open **Zikr**. | The same round opens on the second phrase at **0 of 33**, with a total of **33**. |
| 5 | Reboot the phone, unlock it, launch Vasl and open **Zikr**. | The second phrase and total of **33** are still there. |
| 6 | Return to the tabs, open **Settings** and change the language. | The labels switch to the selected language immediately. |
| 7 | Select **Dark**, then **Light**, in the theme control. | Each theme appears immediately. Opening the round again still shows a total of **33**. |

Post the phone model, Android version and results for each step in [issue #12](https://github.com/doossee/vasl/issues/12). If a step fails, include what appeared or what you felt. Open a follow-up issue for each finding before the next change and close #12 after posting the result.
