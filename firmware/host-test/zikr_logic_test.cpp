// Проверка логики прошивки на компьютере: настоящий скетч + заглушки платы.
// Запуск: ./run.sh
#include "Arduino_stubs.h"
#include "Wire.h"
#include "bluefruit.h"
uint64_t g_us = 0;
int g_pin[64] = {0};
FakeSerial Serial;
TwoWire Wire, Wire1;
FakeBluefruit Bluefruit;

#include "../xiao-proto/zikr_ring_proto.ino"

// Модель руки: покой (0, 0, 1 g), тап = один замер с ударом,
// мотор = толчок при включении и выключении + дрожание, пока он работает.
static std::vector<uint32_t> tapsAtMs;
static float kick = 0, shake = 0;
static int lastMotor = 0, shakeSign = 1;
void fakeAccel(float* x, float* y, float* z) {
  *x = 0; *y = 0; *z = 1;
  uint32_t now = millis();
  for (uint32_t t : tapsAtMs) if (now >= t && now < t + 2) *z += 0.6f;
  int motor = g_pin[PIN_MOTOR];
  if (motor != lastMotor) { *z += kick; lastMotor = motor; }
  if (motor) { shakeSign = -shakeSign; *x += shake * shakeSign; }
}

static void runForMs(uint32_t ms) {
  uint64_t end = g_us + (uint64_t)ms * 1000;
  while (g_us < end) { loop(); g_us += 250; }
}
static void tapAndWait(uint32_t gapMs) { tapsAtMs.push_back(millis() + 1); runForMs(gapMs); }
static void reset(float k, float s) {
  g_us = 0; for (int& p : g_pin) p = 0; tapsAtMs.clear(); kick = k; shake = s; lastMotor = 0;
  zikrMode = false; total = 0; stage = 0; stageCount = 0; lastTapMs = 0; lastActivityMs = 0;
  firstSample = true; motionLevel = 0; candidate = false; patLen = 0; patIdx = 0; motorOn = false;
  ignoreTapsUntil = 0;
  setup(); runForMs(500);
}

static int failures = 0;
static void expectEq(const char* name, long got, long want) {
  printf("%s %s: got %ld, want %ld\n", got == want ? "PASS" : "FAIL", name, got, want);
  if (got != want) failures++;
}

int main() {
  reset(0, 0);
  expectEq("imu_bus_wire1_at_400khz", (long)Wire1.clock, 400000);

  reset(0, 0);
  setZikrMode(true); runForMs(400);
  // после 33-го и 66-го тапа человек делает паузу на длинной вибрации этапа
  for (int i = 0; i < 100; i++) tapAndWait(i == 32 || i == 65 ? 800 : 300);
  expectEq("hundred_taps_counted_with_pause_at_stage_end", total, 100);

  // Известное ограничение v0.1.1: тап во время вибрации конца этапа (400 мс)
  // не виден. Решать по записям с руки: ждать паузы, укоротить сигнал или
  // распознавать тап поверх вибрации.
  reset(0, 0);
  setZikrMode(true); runForMs(400);
  for (int i = 0; i < 33; i++) tapAndWait(i == 32 ? 200 : 300);
  tapAndWait(300);
  expectEq("known_limit_tap_during_stage_vibration_lost", total, 33);

  reset(0, 0);
  setZikrMode(true); runForMs(400);
  for (int i = 0; i < 5; i++) tapAndWait(300);
  setZikrMode(false); runForMs(300);
  setZikrMode(true); runForMs(400);
  expectEq("reenter_keeps_count", total, 5);

  reset(0.6f, 0.05f);
  setZikrMode(true); runForMs(600);
  expectEq("motor_kick_not_counted_on_enter", total, 0);

  reset(0, 0.3f);
  setZikrMode(true); runForMs(400);
  for (int i = 0; i < 33; i++) tapAndWait(300);
  // 33-й тап запустил вибрацию конца этапа (400 мс); ждём, пока мотор
  // остановится, и тапаем через 100 мс после этого.
  runForMs(300);
  tapAndWait(300);
  expectEq("tap_after_stage_vibration_counted", total, 34);

  printf(failures ? "\n%d FAILED\n" : "\nALL PASSED\n", failures);
  return failures ? 1 : 0;
}
