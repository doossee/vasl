#pragma once
#include "Arduino_stubs.h"
#define BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE 0x06
struct BLEUart { void begin() {} int available() { return 0; } int read() { return -1; } void println(const String&) {} };
struct FakeAdvertising {
  void addFlags(int) {} void addTxPower() {} void addService(BLEUart&) {} void addName() {}
  void restartOnDisconnect(bool) {} void setInterval(int, int) {} void setFastTimeout(int) {} void start(int) {}
};
struct FakeBluefruit {
  FakeAdvertising Advertising, ScanResponse;
  void begin() {} void setName(const char*) {} void setTxPower(int) {} bool connected() { return false; }
};
extern FakeBluefruit Bluefruit;
