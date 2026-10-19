#!/usr/bin/env bash
# ============================================================
#  common/fix-cmdline-tools.sh
#  Relocate cmdline-tools/* into cmdline-tools/latest/ -- the
#  layout sdkmanager requires on both Windows and Linux.
#
#  USAGE (called automatically by bootstrap.sh):
#      common/fix-cmdline-tools.sh [SDK_ROOT]
#
#  Default SDK_ROOT: $ANDROID_HOME, or ~/Android/Sdk.
# ============================================================

set -u

_SDK_ROOT="${1:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
_SRC="$_SDK_ROOT/cmdline-tools"
_DST="$_SRC/latest"

if [ ! -d "$_SRC" ]; then
    echo "[fix-cmdline-tools][ERROR] not found: $_SRC" >&2
    exit 2
fi

mkdir -p "$_DST"

shopt -s dotglob nullglob
_moved=0
for item in "$_SRC"/*; do
    name="$(basename "$item")"
    [ "$name" = "latest" ] && continue
    if mv "$item" "$_DST/"; then
        echo "[fix-cmdline-tools] moved: $name" >&2
        _moved=$((_moved + 1))
    else
        echo "[fix-cmdline-tools][WARN] move failed: $name" >&2
    fi
done

if [ "$_moved" -eq 0 ]; then
    echo "[fix-cmdline-tools] nothing to move under $_SRC, skipping." >&2
fi

if [ -x "$_DST/bin/sdkmanager" ]; then
    echo "[fix-cmdline-tools] OK: sdkmanager is now at $_DST/bin/" >&2
    exit 0
fi

echo "[fix-cmdline-tools][ERROR] still missing after move: $_DST/bin/sdkmanager" >&2
exit 1
