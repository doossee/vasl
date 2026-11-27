// ============================================================
//  Vasl — prototype v0.1.1
//  Board: Seeed XIAO nRF52840 Sense
//  (Arduino: board package "Seeed nRF52 Boards", NOT the mbed version)
//  Library: "Seeed Arduino LSM6DS3"
//
//  What it does:
//   - hold the touch-sensitive mark ~1.2 s  -> zikr mode on/off
//   - in zikr mode, a light tap on the finger -> +1, short vibration
//   - sequence 33 / 33 / 34 with a special vibration between stages
//   - auto-exit from the mode after 25 s without taps
//   - the count is not reset on exiting the mode (reset only with command r)
//   - while the motor runs (and VIB_SETTLE_MS after), taps are not counted
//   - filter: if the hand moves a lot, taps are not counted
//   - Bluetooth: name "VaslProto", the count is visible in the
//     "Bluefruit Connect" app (UART section)
//   - raw accelerometer data logging over USB (command "l")
//
//  Commands (via Serial Monitor or UART in Bluefruit Connect):
//   l        — raw data logging on/off (USB only)
//   z        — zikr mode on/off (fallback, without the mark)
//   r        — reset the count
//   s        — status
//   t0.35    — tap threshold (in g), lower = more sensitive
//   m0.12    — "hand is moving" threshold (in g)
// ============================================================

#include <bluefruit.h>
#include <Wire.h>
#include "LSM6DS3.h"

// ---------- Wiring ----------
const int PIN_TOUCH = 1;  // D1 <- OUT pin of the TTP223 sensor
const int PIN_MOTOR = 2;  // D2 -> 1 kΩ resistor -> transistor base

// ---------- Settings ----------
float TAP_THRESHOLD = 0.35f;          // acceleration jump between samples, g
float MOTION_LIMIT  = 0.12f;          // average hand-movement "noise", g
const uint32_t SAMPLE_US          = 2500;   // 400 samples per second
const uint32_t TAP_REFRACTORY_MS  = 120;    // minimum between taps
const uint32_t TAP_CONFIRM_MS     = 80;     // window to check "is it a short hit"
const uint16_t TAP_MAX_LOUD       = 14;     // how many loud samples are allowed in the window
const uint32_t HOLD_TO_TOGGLE_MS  = 1200;   // mark hold
const uint32_t IDLE_TIMEOUT_MS    = 25000;  // auto-exit from the mode
const uint32_t VIB_SETTLE_MS      = 50;     // the housing still shakes after vibration; a guess, tune from recordings

const uint8_t STAGES[] = {33, 33, 34};      // SubhanAllah / Alhamdulillah / Allahu Akbar
const uint8_t STAGE_COUNT = sizeof(STAGES);

// ---------- Objects ----------
LSM6DS3 imu(I2C_MODE, 0x6A);
BLEUart bleuart;

// ---------- State ----------
bool zikrMode = false;
uint32_t total = 0;          // total for the session
uint8_t stage = 0;           // current stage
uint8_t stageCount = 0;      // count within the stage
uint32_t lastTapMs = 0;
uint32_t lastActivityMs = 0;
bool logging = false;

float prevAx = 0, prevAy = 0, prevAz = 0;
bool firstSample = true;
float motionLevel = 0;       // smoothed hand-movement level

bool candidate = false;      // checking a possible tap
uint32_t candidateStart = 0;
uint16_t loudCount = 0;

bool touchDown = false;
bool toggledThisTouch = false;
uint32_t touchStart = 0;

uint32_t nextSampleUs = 0;
uint32_t ignoreTapsUntil = 0;   // until this moment, samples are motor shaking

// ---------- Vibration (no delays in code) ----------
struct Step { uint16_t on; uint16_t off; };
Step pattern[6];
uint8_t patLen = 0, patIdx = 0;
bool motorOn = false;
uint32_t stepStart = 0;

void vibrate(const Step* p, uint8_t n) {
  if (n > 6) n = 6;
  for (uint8_t i = 0; i < n; i++) pattern[i] = p[i];
  patLen = n; patIdx = 0;
  motorOn = true; stepStart = millis();
  uint32_t busyMs = VIB_SETTLE_MS;
  for (uint8_t i = 0; i < n; i++) busyMs += p[i].on + p[i].off;
  ignoreTapsUntil = stepStart + busyMs;
  candidate = false;
  digitalWrite(PIN_MOTOR, HIGH);
}

void updateMotor() {
  if (patIdx >= patLen) return;
  uint32_t now = millis();
  if (motorOn) {
    if (now - stepStart >= pattern[patIdx].on) {
      digitalWrite(PIN_MOTOR, LOW); motorOn = false; stepStart = now;
    }
  } else if (now - stepStart >= pattern[patIdx].off) {
    patIdx++;
    if (patIdx < patLen) { digitalWrite(PIN_MOTOR, HIGH); motorOn = true; stepStart = now; }
  }
}

const Step VIB_TAP[]     = {{40, 0}};
const Step VIB_ENTER[]   = {{200, 0}};
const Step VIB_EXIT[]    = {{80, 100}, {80, 0}};
const Step VIB_STAGE[]   = {{400, 0}};
const Step VIB_DONE[]    = {{150, 120}, {150, 120}, {150, 0}};

// ---------- LED (built-in RGB, lit on LOW) ----------
uint32_t ledOffAt = 0;
bool ledActive = false;

void ledsOff() {
  digitalWrite(LED_RED, HIGH); digitalWrite(LED_GREEN, HIGH); digitalWrite(LED_BLUE, HIGH);
}
void ledFlash(int pin, uint16_t ms) {
  ledsOff(); digitalWrite(pin, LOW);
  ledOffAt = millis() + ms; ledActive = true;
}
void updateLed() {
  if (ledActive && (int32_t)(millis() - ledOffAt) >= 0) { ledsOff(); ledActive = false; }
}

// ---------- Messages ----------
void send(const String& msg) {
  Serial.println(msg);
  if (Bluefruit.connected()) bleuart.println(msg);
}

void sendStatus() {
  send(String("MODE:") + (zikrMode ? "ON" : "OFF") +
       " TOTAL:" + total +
       " STAGE:" + (stage + 1) + "/" + STAGE_COUNT +
       " COUNT:" + stageCount + "/" + STAGES[stage] +
       " TAP:" + String(TAP_THRESHOLD, 2) +
       " MOTION:" + String(MOTION_LIMIT, 2));
}

// ---------- Zikr mode ----------
void setZikrMode(bool on) {
  zikrMode = on;
  lastActivityMs = millis();
  candidate = false;
  if (on) {
    // do not reset the count: SPEC 9a R1 "the count never resets by itself"
    vibrate(VIB_ENTER, 1);
    ledFlash(LED_GREEN, 500);
  } else {
    vibrate(VIB_EXIT, 2);
    ledFlash(LED_RED, 300);
  }
  sendStatus();
}

void onTap() {
  uint32_t now = millis();
  lastTapMs = now;
  lastActivityMs = now;
  total++;
  stageCount++;

  if (stageCount >= STAGES[stage]) {
    if (stage + 1 < STAGE_COUNT) {
      stage++; stageCount = 0;
      vibrate(VIB_STAGE, 1);
      ledFlash(LED_BLUE, 400);
      send(String("STAGE_DONE -> ") + (stage + 1));
    } else {
      vibrate(VIB_DONE, 3);
      ledFlash(LED_BLUE, 1000);
      send(String("SEQUENCE_DONE TOTAL:") + total);
      stage = 0; stageCount = 0;   // start over
    }
  } else {
    vibrate(VIB_TAP, 1);
    ledFlash(LED_GREEN, 30);
  }
  send(String("COUNT:") + stageCount + " TOTAL:" + total);
}

// ---------- Accelerometer sample processing ----------
void processSample() {
  float ax = imu.readFloatAccelX();
  float ay = imu.readFloatAccelY();
  float az = imu.readFloatAccelZ();

  if (firstSample) { prevAx = ax; prevAy = ay; prevAz = az; firstSample = false; return; }

  // "jerk": how sharply the acceleration changed since the previous sample
  float dx = ax - prevAx, dy = ay - prevAy, dz = az - prevAz;
  float jerk = sqrtf(dx * dx + dy * dy + dz * dz);
  prevAx = ax; prevAy = ay; prevAz = az;

  uint32_t now = millis();
  bool tapDetected = false;
  bool motorShake = (int32_t)(now - ignoreTapsUntil) < 0;

  // smoothed hand-movement level (a tap itself barely raises it);
  // shaking from our own motor is not counted as hand movement
  if (!motorShake) {
    float clipped = jerk < TAP_THRESHOLD ? jerk : TAP_THRESHOLD;
    motionLevel += 0.01f * (clipped - motionLevel);
  }

  if (zikrMode && !motorShake) {
    if (!candidate) {
      if (jerk > TAP_THRESHOLD &&
          now - lastTapMs > TAP_REFRACTORY_MS &&
          motionLevel < MOTION_LIMIT) {
        candidate = true; candidateStart = now; loudCount = 0;
      }
    } else {
      if (jerk > TAP_THRESHOLD * 0.5f) loudCount++;
      if (now - candidateStart >= TAP_CONFIRM_MS) {
        candidate = false;
        if (loudCount <= TAP_MAX_LOUD) { onTap(); tapDetected = true; }   // short hit = tap
        // long "loud" series = hand movement, not a tap
      }
    }
  }

  if (logging) {
    Serial.print(now); Serial.print(',');
    Serial.print(ax, 3); Serial.print(',');
    Serial.print(ay, 3); Serial.print(',');
    Serial.print(az, 3); Serial.print(',');
    Serial.print(jerk, 3); Serial.print(',');
    Serial.print(motionLevel, 3); Serial.print(',');
    Serial.print(zikrMode ? 1 : 0); Serial.print(',');
    Serial.println(tapDetected ? 1 : 0);
  }
}

// ---------- Touch mark ----------
void processTouch() {
  uint32_t now = millis();
  if (digitalRead(PIN_TOUCH) == HIGH) {
    if (!touchDown) { touchDown = true; touchStart = now; toggledThisTouch = false; }
    else if (!toggledThisTouch && now - touchStart >= HOLD_TO_TOGGLE_MS) {
      toggledThisTouch = true;
      setZikrMode(!zikrMode);
    }
  } else {
    touchDown = false;
  }
}

// ---------- Commands ----------
void handleCommand(String cmd) {
  cmd.trim();
  if (cmd.length() == 0) return;
  char c = cmd.charAt(0);
  if (c == 'l') {
    logging = !logging;
    Serial.println(logging ? "LOG_START ms,ax,ay,az,jerk,motion,mode,tap" : "LOG_STOP");
  } else if (c == 'z') {
    setZikrMode(!zikrMode);
  } else if (c == 'r') {
    total = 0; stage = 0; stageCount = 0; sendStatus();
  } else if (c == 's') {
    sendStatus();
  } else if (c == 't') {
    float v = cmd.substring(1).toFloat();
    if (v > 0.05f && v < 4.0f) TAP_THRESHOLD = v;
    sendStatus();
  } else if (c == 'm') {
    float v = cmd.substring(1).toFloat();
    if (v > 0.01f && v < 2.0f) MOTION_LIMIT = v;
    sendStatus();
  } else {
    send("UNKNOWN: " + cmd);
  }
}

String serialBuf, bleBuf;

void readCommands() {
  while (Serial.available()) {
    char c = (char)Serial.read();
    if (c == '\n' || c == '\r') { handleCommand(serialBuf); serialBuf = ""; }
    else serialBuf += c;
  }
  while (bleuart.available()) {
    char c = (char)bleuart.read();
    if (c == '\n' || c == '\r') { handleCommand(bleBuf); bleBuf = ""; }
    else bleBuf += c;
  }
  // Bluefruit Connect sometimes sends a command without a newline
  if (bleBuf.length() > 0 && !bleuart.available()) { handleCommand(bleBuf); bleBuf = ""; }
}

// ---------- Bluetooth ----------
void startBle() {
  Bluefruit.begin();
  Bluefruit.setName("VaslProto");
  Bluefruit.setTxPower(4);
  bleuart.begin();

  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addTxPower();
  Bluefruit.Advertising.addService(bleuart);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  Bluefruit.Advertising.setInterval(32, 244);
  Bluefruit.Advertising.setFastTimeout(30);
  Bluefruit.Advertising.start(0);
}

// ---------- Startup ----------
void setup() {
  Serial.begin(115200);

  pinMode(PIN_TOUCH, INPUT);
  pinMode(PIN_MOTOR, OUTPUT);
  digitalWrite(PIN_MOTOR, LOW);
  pinMode(LED_RED, OUTPUT); pinMode(LED_GREEN, OUTPUT); pinMode(LED_BLUE, OUTPUT);
  ledsOff();

#ifdef PIN_LSM6DS3TR_C_POWER
  pinMode(PIN_LSM6DS3TR_C_POWER, OUTPUT);
  digitalWrite(PIN_LSM6DS3TR_C_POWER, HIGH);
  delay(10);
#endif

  imu.settings.accelSampleRate = 416;   // Hz
  imu.settings.accelRange = 4;          // ±4 g
  if (imu.begin() != 0) {
    // accelerometer error: blink red
    while (true) { ledFlash(LED_RED, 200); delay(400); updateLed(); delay(400); }
  }
  Wire1.setClock(400000);   // on the XIAO Sense the accelerometer is on Wire1, not Wire

  startBle();

  ledFlash(LED_BLUE, 300);
  const Step hello[] = {{60, 80}, {60, 0}};
  vibrate(hello, 2);

  nextSampleUs = micros();
  Serial.println("VaslProto v0.1 ready. Commands: l z r s t<val> m<val>");
}

void loop() {
  uint32_t nowUs = micros();
  if ((int32_t)(nowUs - nextSampleUs) >= 0) {
    nextSampleUs += SAMPLE_US;
    processSample();
  }

  processTouch();
  readCommands();
  updateMotor();
  updateLed();

  if (zikrMode && millis() - lastActivityMs > IDLE_TIMEOUT_MS) {
    setZikrMode(false);
  }
}
