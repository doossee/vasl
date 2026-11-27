// Arduino stubs for checking the firmware logic on a computer (not for the board).
#pragma once
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

extern uint64_t g_us;
extern int g_pin[64];
inline uint32_t micros() { return (uint32_t)g_us; }
inline uint32_t millis() { return (uint32_t)(g_us / 1000); }
inline void delay(uint32_t ms) { g_us += (uint64_t)ms * 1000; }
#define INPUT 0
#define OUTPUT 1
#define HIGH 1
#define LOW 0
inline void pinMode(int, int) {}
inline void digitalWrite(int p, int v) { g_pin[p] = v; }
inline int digitalRead(int p) { return g_pin[p]; }
#define LED_RED 11
#define LED_GREEN 13
#define LED_BLUE 12
#define PIN_LSM6DS3TR_C_POWER 15

class String {
 public:
  std::string s;
  String() {}
  String(const char* c) : s(c) {}
  String(const std::string& x) : s(x) {}
  String(int v) : s(std::to_string(v)) {}
  String(unsigned v) : s(std::to_string(v)) {}
  String(float v, int d) { char b[32]; snprintf(b, sizeof b, "%.*f", d, v); s = b; }
  void trim() {
    size_t a = s.find_first_not_of(" \t\r\n"), b = s.find_last_not_of(" \t\r\n");
    s = a == std::string::npos ? "" : s.substr(a, b - a + 1);
  }
  unsigned length() const { return (unsigned)s.size(); }
  char charAt(unsigned i) const { return i < s.size() ? s[i] : 0; }
  String substring(unsigned i) const { return String(i <= s.size() ? s.substr(i) : ""); }
  float toFloat() const { return (float)atof(s.c_str()); }
  String& operator+=(char c) { s += c; return *this; }
};
inline String operator+(const String& a, const String& b) { return String(a.s + b.s); }

struct FakeSerial {
  std::vector<std::string> lines; std::string cur; std::string in;
  void begin(unsigned long) {}
  int available() { return (int)in.size(); }
  int read() { int c = in[0]; in.erase(0, 1); return c; }
  void print(const String& v) { cur += v.s; }
  void print(const char* v) { cur += v; }
  void print(char v) { cur += v; }
  void print(int v) { cur += std::to_string(v); }
  void print(unsigned v) { cur += std::to_string(v); }
  void print(float v, int d) { cur += String(v, d).s; }
  template <typename T> void println(T v) { print(v); lines.push_back(cur); cur.clear(); }
};
extern FakeSerial Serial;
