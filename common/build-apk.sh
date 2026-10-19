#!/usr/bin/env bash
# ============================================================
#  common/build-apk.sh
#  Build an Android APK (output: build/app/outputs/flutter-apk/)
#
#  USAGE:
#      bash common/build-apk.sh                       (current dir, --debug)
#      bash common/build-apk.sh example1              (target subdir)
#      bash common/build-apk.sh example1 --release    (release build)
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

_PROJ="${1:-.}"
[ $# -gt 0 ] && shift

_MODE="--debug"
_EXTRA=()

while [ $# -gt 0 ]; do
    case "$1" in
        --debug|--release|--profile) _MODE="$1" ;;
        *) _EXTRA+=("$1") ;;
    esac
    shift
done

if [ ! -d "$_PROJ" ]; then
    echo "[build-apk][ERROR] Directory not found: $_PROJ"
    exit 1
fi

_ABS="$(cd "$_PROJ" && pwd)"

if [ ! -f "$_ABS/pubspec.yaml" ]; then
    echo "[build-apk][ERROR] $_ABS is not a Flutter project (missing pubspec.yaml)."
    echo "            Run first: bash common/setup-example.sh $_PROJ"
    exit 1
fi

cd "$_ABS" || exit 1

echo "[build-apk] flutter pub get ..."
if ! flutter pub get; then
    exit 1
fi

echo "[build-apk] flutter build apk $_MODE ${_EXTRA[*]:-}"
# Use an explicit branch: bash 3.2 (default on macOS) treats an empty
# "${_EXTRA[@]}" as an unbound variable when `set -u` is active.
if [ ${#_EXTRA[@]} -gt 0 ]; then
    flutter build apk "$_MODE" "${_EXTRA[@]}"
else
    flutter build apk "$_MODE"
fi
_ERR=$?

if [ "$_ERR" -eq 0 ]; then
    echo
    echo "[build-apk] Build succeeded:"
    echo "            $_ABS/build/app/outputs/flutter-apk/"
    ls -1 "$_ABS/build/app/outputs/flutter-apk/"*.apk 2>/dev/null
fi

exit "$_ERR"
