#!/usr/bin/env bash
# ============================================================
#  example2/run-emulator.sh
#  Run the current Flutter project on an Android emulator.
#
#  STEPS:
#    1) Load PATH (source common/env.sh)
#    2) Auto-launch emulator (no-op if already running)
#    3) Wait for boot, then flutter run
# ============================================================

set -u
_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=../common/env.sh
source "$_SCRIPT_DIR/../common/env.sh"
cd "$_SCRIPT_DIR" || exit 1

echo
echo "[run-emulator] Current device list:"
flutter devices
echo

# Launch emulator (no-op if already running)
bash "$_SCRIPT_DIR/../common/start-emulator.sh"

echo
echo "[run-emulator] Waiting for the emulator to boot (max 5 min) ..."
if command -v adb >/dev/null 2>&1; then
    _i=0
    while [ "$_i" -lt 60 ]; do
        _i=$((_i + 1))
        _state="$(adb get-state 2>/dev/null | tr -d '\r')"
        _boot="$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
        [ "$_state" = "device" ] && [ "$_boot" = "1" ] && break
        sleep 5
    done
fi

echo
echo "[run-emulator] Running flutter run ..."
echo "                First time is slow (Gradle download, first compile)."
flutter run
exit $?
