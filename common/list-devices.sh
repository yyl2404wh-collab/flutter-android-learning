#!/usr/bin/env bash
# ============================================================
#  common/list-devices.sh
#  Show AVD list, adb device list, and flutter devices.
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

echo "=== AVD list ==="
emulator -list-avds 2>/dev/null || echo "(emulator not available)"
echo

echo "=== adb devices ==="
adb devices 2>/dev/null || echo "(adb not available)"
echo

echo "=== flutter devices ==="
flutter devices
echo

echo "=== Hints ==="
echo "  - If no emulator shows up, run common/start-emulator.sh first."
echo "  - If a physical device does not show up, check USB debugging"
echo "    and udev rules for your device vendor."
