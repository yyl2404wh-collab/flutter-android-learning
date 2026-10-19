#!/usr/bin/env bash
# ============================================================
#  common/run-example.sh
#  Run flutter run on a given Flutter project.
#
#  USAGE:
#      bash common/run-example.sh                (current dir)
#      bash common/run-example.sh example1       (target subdir)
#      bash common/run-example.sh ~/apps/myapp   (absolute path)
#
#  Extra args are forwarded to flutter run, e.g.:
#      bash common/run-example.sh example1 -d emulator-5554 --release
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

_PROJ="${1:-.}"
[ $# -gt 0 ] && shift

if [ ! -d "$_PROJ" ]; then
    echo "[run-example][ERROR] Directory not found: $_PROJ"
    exit 1
fi

_ABS="$(cd "$_PROJ" && pwd)"

if [ ! -f "$_ABS/pubspec.yaml" ]; then
    echo "[run-example][ERROR] $_ABS is not a Flutter project (missing pubspec.yaml)."
    echo "             Run first: bash common/setup-example.sh $_PROJ"
    exit 1
fi

cd "$_ABS" || exit 1

echo "[run-example] flutter pub get ..."
if ! flutter pub get; then
    exit 1
fi

echo "[run-example] flutter run $*"
flutter run "$@"
exit $?
