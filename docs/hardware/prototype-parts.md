# Vasl: parts for the trial version

Date: 2026-11-25. For the hardware developer building the prototype. Prices and availability were not checked.
Decision 2026-11-25: the mock-up is built **from ready-made modules; the ring shape is not needed**.
Decision 2026-11-27: the hardware developer builds the prototype **from their own parts**. Set 1 below is an example; only the requirements from the section "If you use your own parts" are mandatory.
Markers: **[D]** — per manufacturer documentation or code; **[A]** — assumption from SPEC or experience, verify before buying.

## What the device must do

1. Worn on the ring finger. Counts light thumb taps on the palm side (accelerometer).
2. Counting mode is turned on by holding the touch-sensitive mark on top for 1.2 s.
3. Responds with vibration and light. Sends the count and raw accelerometer data over Bluetooth.
4. Required accelerometer rate: 400 Hz, range ±4 g.

## If you use your own parts

**First, write to the founder or in the repository which controller, accelerometer, touch sensor and motor you have.** The firmware `zikr_ring_proto.ino` is written for the Seeed XIAO nRF52840 Sense; on another board it will have to be ported, and this needs to be planned.

### Minimum part requirements

| Block | Requirement | Suitable, for example |
|---|---|---|
| Controller | Bluetooth LE (Nordic UART service required), Arduino or equivalent | nRF52840, ESP32 / ESP32-C3 / ESP32-S3 |
| Accelerometer | 3 axes, range ±4 g, **400 samples per second**, every sample is read (I²C 400 kHz or SPI) | LSM6DS3 / LSM6DSO, LIS2DW12, LIS3DH, BMA400, ADXL345, MPU-6050 |
| Mark | capacitive touch sensor; a button is fine at first | TTP223 |
| Vibration | noticeable response ≤ 150 ms from the tap | coin motor via a transistor, DRV2605L |
| Power | Li-Po with protection and charging; USB power is fine for the first recordings | — |
| Mounting | sensor **rigidly** on the ring finger, tap on the palm side of the finger base | ring blank, bracket |

Examples in the right column are from memory **[A]**: check the range and rate against your part's documentation.

### What must stay as is (the app relies on it)

1. **Bluetooth:** name `VaslProto`, Nordic UART service, text commands and messages from `docs/SPEC.md` §6 (`z`, `r`, `s`, `t…`, `m…`, `l`; `MODE:…`, `COUNT:…`, `STAGE_DONE`, `SEQUENCE_DONE`).
2. **Data logging:** CSV in the SPEC §4.4 format: `ms,ax,ay,az,jerk,motion,mode,tap`, acceleration in g, time in ms. Rate: **actual** 400 samples per second, check it with the `ms` column.
3. **Behavior** from firmware v0.1.1: holding the mark for 1.2 s — on/off; auto-exit after 25 s; the count never resets by itself; while the motor runs, taps are not counted.
4. **The tap algorithm and its numbers** (SPEC §4.1) must not be changed when porting: we change them only based on recorded data. Logic checks: `firmware/host-test/run.sh`.

## Set 1. Example: mock-up on XIAO nRF52840 Sense

| # | Part | What to get | Qty |
|---|---|---|---|
| 1 | Controller + Bluetooth + accelerometer | Seeed XIAO nRF52840 **Sense** (specifically Sense: it has the LSM6DS3TR-C; 21 × 17.8 mm; BQ25101 charger on the board) **[D]** | 2 |
| 2 | Touch sensor (mark) | TTP223 module (TTP223-BA6: 2.0–5.5 V, ~1.5 µA) **[D]**. Mode: while touched — high level; check, it is set by jumpers | 2 |
| 3 | Vibration motor | coin ERM 3 V, 8–10 mm, up to ~90 mA running and ~120 mA starting current **[D, C1026]** | 3 |
| 4 | Motor switch | NPN S8050 or 2N2222 | 3 |
| 5 | Diode | 1N4148, in parallel with the motor | 3 |
| 6 | Resistors | 1 kΩ (base), 10 kΩ (base to ground, so the motor does not turn on at startup) | 5 each |
| 7 | Capacitors | 100 µF and 100 nF next to the motor | 3 each |
| 8 | Battery | Li-Po 3.7 V 80–150 mAh **with a protection board** | 2 |
| 9 | Small items | thin flexible wire (30 AWG, silicone), heat-shrink tubing, USB-C data cable | — |
| 10 | Finger base | cheap adjustable ring blank or a rigid bracket, plus Velcro; Kapton tape, double-sided tape | 2 |

Optional, for better vibration: **DRV2605L** module (2–5.2 V, ERM and LRA, I²C 0x5A) **[D]** + LRA motor. Requires firmware changes.

### How to assemble without the ring shape

- **On the ring finger:** the finger base, the XIAO board on top of it, and the TTP223 module on top of the board. Hold the board **rigidly**: soft tape can dampen the impact, and the data will not be usable.
- **Between the TTP223 and the board** put a 3–5 mm spacer (plastic): the sensor may react to the board itself and to the finger under it. Check that it stays silent without a touch.
- **On the back of the hand (Velcro):** the battery on a thin wire, so the finger is not weighed down.
- **The tap** is made with the thumb on the palm side of the finger base.
- **The motor** is mounted on the same finger base: it will sit the same way in the ring and will interfere with the accelerometer the same way.
- Between the board and metal — Kapton tape. Do not cover the XIAO antenna with metal or the battery.

### Work order

1. **Before soldering:** flash one bare XIAO Sense over USB. Press it against the finger, turn on the mode with the `z` command, record raw data with the `l` command (commands via Serial Monitor). If the taps are not visible already at this point, do not solder further; send the recording.
2. Add the TTP223, check the 1.2 s hold.
3. Add the motor, check that vibration does not add to the count.
4. Add the battery, check over Bluetooth (Bluefruit Connect app, UART, name `VaslProto`).

### What the mock-up tests and what it does not

| Tests | Does not test |
|---|---|
| Whether finger taps are visible to the accelerometer at 400 Hz | 98% accuracy in the ring housing |
| Turning on with the mark, auto-exit, stages | Comfort, thickness, weight |
| Vibration strength and duration, whether it interferes with counting | Vibration of a thin 2.4–3 mm motor |
| Bluetooth connection and threshold tuning (commands `t`, `m`) | Runtime on 15 mAh, water resistance, antenna in metal |

### Wiring

| From | To |
|---|---|
| TTP223 VCC / GND / OUT | 3V3 / GND / **D1** |
| XIAO **D2** | 1 kΩ → NPN base; 10 kΩ from base to GND |
| NPN emitter / collector | GND / motor minus |
| Motor plus | 3V3 (see below) |
| 1N4148 | in parallel with the motor, stripe (cathode) to plus |
| Li-Po + / − | BAT+ / BAT− (double-check polarity before soldering) |

Check before assembly:
- **3V3 current.** The allowed current of the 3V3 pin was not found in the documentation. Motor starting current is ~120 mA: check the board schematic.
- **Charging.** Set 50 mA: P0.13 with no pull resistor, in high impedance; LOW gives 100 mA **[D]**.
- **Do not set P0.14 HIGH**, especially while charging: it can damage P0.31 **[D]**.
- Do not connect modules with I²C pull-ups to the battery voltage: the controller pins are rated for 3.3 V **[A]**.

## Firmware

File `firmware/xiao-proto/zikr_ring_proto.ino`, **v0.1.1** (Arduino, Seeed nRF52 Boards package, **not mbed**, Seeed Arduino LSM6DS3 library). **It has never been built with the real compiler for the board**: the hardware developer's first build may produce errors; send them.

Fixed in v0.1.1 (2026-11-27), verified only on a computer with stubs instead of the board (`firmware/host-test/run.sh`, 6 checks):
1. The 400 kHz speed is now set on the accelerometer bus `Wire1` **[D]**.
2. While the motor runs and for 50 ms after, taps are not counted, and motor shaking is not counted as hand movement. 50 ms is a guess; tune it from recordings (`VIB_SETTLE_MS`).
3. Exiting the mode no longer resets the count; it can be reset only with the `r` command. For now the count lives in memory and is lost when power is turned off.

Known but not fixed:
- **A tap during the end-of-stage vibration (400 ms) is not counted.** If the person does not pause, one tap is lost at each stage: ~3 out of 100, which is below the 98% target (SPEC §4.3). Decide based on recordings: a pause, a shorter signal, or detection on top of the vibration.
- Stages 33/33/34 are hard-coded; there is no double tap, battery charge level, or raw data over Bluetooth.
- A 40 ms vibration may be barely felt: one LRA without a driver has a 50 ms rise time (Vybronics VG0832022D) **[D]**. Tune it on the hand.
- In the board definition `LED_STATE_ON` = 1, but the sketch turns the LEDs on with LOW **[D]**. If the colors behave inverted, report it.

## Set 2. Chips for a ring-sized board (do NOT buy now)

For discussions with the factory; the hardware developer does not need this.


| Block | Candidate |
|---|---|
| BLE controller | nRF52805 WLCSP 2.48 × 2.46 mm **[D]**; nRF52832 / nRF52840 are more powerful and more convenient for debugging **[A]** |
| Accelerometer | LIS2DW12 (1.6–1600 Hz, single and double tap) **[D]** or BMA400 (2 × 2 × 0.95 mm, up to 800 Hz, taps) **[D]** |
| Touch | AT42QT1010-MAHR (2.05 × 2 × 0.55 mm, 1.8–5.5 V; resets after a ~60 s hold) or AT42QT1011 (no reset) **[D]** |
| Vibration | DRV2605L driver **[D]**; a thin motor was not found |
| Charging wired / wireless | BQ25100 (1.6 × 0.9 mm, 10–250 mA) / LTC4124 (2 × 2 mm, 10/25/50/100 mA) **[D]** |
| 1.8 V power | TPS7A02 or TPS62840 **[A]** |
| Battery | Grepow GRP170722: 15 mAh, 1.7 × 6.5 × 21.8 mm **[D]** |
| Light | side-emitting RGB LED ~1 × 1 mm, model not chosen |
| Compass (v2) | LIS2MDL or MMC5603 **[A]** |

**Conflict with the ring size.** The ring batteries found are 1.6–1.7 mm thick and 6.5 mm wide. SPEC assumes 1.2 mm with a ring width of ~6 mm. With a 1.7 mm cell, the ring thickness comes out to ~2.9 mm instead of 2.4.

## What the hardware developer must send back

1. Video: turning on with the mark, 33 taps, vibration, exiting the mode.
2. CSV recordings per SPEC §4.4 (with a known number of taps).
3. Measured actual accelerometer rate and current: at rest and during vibration.

## Sources

- https://wiki.seeedstudio.com/XIAO_BLE/
- https://github.com/Seeed-Studio/Adafruit_nRF52_Arduino (variants), https://github.com/Seeed-Studio/Seeed_Arduino_LSM6DS3
- https://www.tontek.com.tw/product/product2?lang=&idx=243
- https://www.ti.com/product/DRV2605L , https://github.com/adafruit/Adafruit_DRV2605_Library
- https://www.vybronics.com/products/coin-vibration-motors/lra , https://www.mouser.com/datasheet/2/321/28821-Flat-Coin-Vibration-Motor-Documentation-369707.pdf
- https://www.nordicsemi.com/Products/nRF52805 , https://www.st.com/en/mems-and-sensors/lis2dw12.html , https://cdn.sparkfun.com/assets/e/9/e/6/0/BMA400-Datasheet.pdf
- https://mouser.com/datasheet/2/268/doc8287-1180961.pdf , https://ti.com/lit/gpn/BQ25100 , https://www.mouser.in/new/analog-devices/adi-ltc4124-wireless-charger/
- https://www.grepow.com/wearables/smart-ring.html , https://grepow.com/shaped-battery/curved-battery.html
