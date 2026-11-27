#pragma once
#include "Arduino_stubs.h"
#define I2C_MODE 0
void fakeAccel(float* x, float* y, float* z);  // provided by the test
struct LSM6DS3 {
  struct { int accelSampleRate = 0; int accelRange = 0; } settings;
  float x = 0, y = 0, z = 0;
  LSM6DS3(uint8_t, uint8_t) {}
  int begin() { return 0; }
  float readFloatAccelX() { fakeAccel(&x, &y, &z); return x; }
  float readFloatAccelY() { return y; }
  float readFloatAccelZ() { return z; }
};
