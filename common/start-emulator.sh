#!/usr/bin/env bash
# ============================================================
#  common/start-emulator.sh
#  Launch an Android emulator AVD.
#
#  USAGE:
#      bash common/start-emulator.sh                (auto-pick first AVD)
#      bash common/start-emulator.sh my_avd         (start a named AVD)
#      bash common/start-emulator.sh --list / -l    (list AVDs only)
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

_ACTION="run"
_AVD=""

case "${1:-}" in
    --list|-l) _ACTION="list" ;;
esac

if [ "$_ACTION" = "list" ]; then
    echo "[emulator] Available AVDs:"
    if ! emulator -list-avds; then
        echo "[emulator][ERROR] emulator command not found or failed."
        exit 1
    fi
    exit 0
fi

if [ -n "${1:-}" ] && [ "${1:-}" != "--list" ] && [ "${1:-}" != "-l" ]; then
    _AVD="$1"
fi

if [ -z "$_AVD" ]; then
    _AVD="$(emulator -list-avds 2>/dev/null | head -n 1)"
fi

if [ -z "$_AVD" ]; then
    echo "[emulator][ERROR] No AVD available. Create one with:"
    echo "    avdmanager create avd -n my_avd -k \"system-images;android-36;google_apis;x86_64\" -d pixel"
    echo "    See INSTALL.md for details."
    exit 1
fi

# No-op when an emulator is already running.
if command -v adb >/dev/null 2>&1; then
    if adb devices 2>/dev/null | grep -qE '^emulator-[0-9]+[[:space:]]+device'; then
        echo "[emulator] An emulator is already running. Skipping launch."
        adb devices | grep -E '^emulator-[0-9]+'
        exit 0
    fi
fi

if [ "$(uname -s)" = "Linux" ] && [ ! -r /dev/kvm ]; then
    echo "[emulator][WARN] /dev/kvm is not readable - boot will be very slow."
    echo "                 Fix: sudo usermod -aG kvm \$USER  (then log out / log in)"
fi

_LOG="${TMPDIR:-/tmp}/vibe_flutter_emulator_${_AVD}.log"
echo "[emulator] Starting AVD: $_AVD"
echo "[emulator] Hint: first boot is slow (5~15 minutes). Wait for the emulator"
echo "           to fully boot before flutter run can detect it."
echo "[emulator] This call does not block. Log: $_LOG"
echo "[emulator] To kill later: adb -s emulator-5554 emu kill"

nohup emulator -avd "$_AVD" -no-snapshot-load -no-boot-anim >"$_LOG" 2>&1 &
exit 0
