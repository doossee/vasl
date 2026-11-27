#!/bin/sh
# Собирает скетч с заглушками и запускает проверки логики (на Mac или Linux).
set -e
mkdir -p "$(dirname "$0")/build"
cd "$(dirname "$0")"
c++ -std=c++17 -Wall -Wextra -Wno-unused-parameter -I stubs -o build/zikr_logic_test zikr_logic_test.cpp
build/zikr_logic_test
