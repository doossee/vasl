#pragma once
#include "Arduino_stubs.h"
struct TwoWire { uint32_t clock = 0; void begin() {} void setClock(uint32_t c) { clock = c; } };
extern TwoWire Wire, Wire1;
