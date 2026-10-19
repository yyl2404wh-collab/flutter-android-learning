#!/usr/bin/env bash
# ============================================================
#  common/clean-example.sh
#  Remove generated build/platform files so an example (or all
#  examples) is restored to its committed "initial" state.
#
#  KEPT  : lib/  test/  assets/  pubspec.yaml  analysis_options.yaml
#           .gitignore  README.md  run-emulator.*  run-chrome.*
#  REMOVED: android/  ios/  web/  windows/  linux/  macos/
#            build/  .dart_tool/  .idea/  *.iml
#            .metadata  .flutter-plugins  .flutter-plugins-dependencies
#            .packages  pubspec.lock
#
#  USAGE:
#      bash common/clean-example.sh             -> clean ALL examples
#      bash common/clean-example.sh example2    -> clean one example
#      bash common/clean-example.sh --list      -> show what would be removed
#      bash common/clean-example.sh example2 --list
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
_ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"

_LIST=0
_TARGET=""

for arg in "$@"; do
    case "$arg" in
        --list|-l) _LIST=1 ;;
        *) _TARGET="$arg" ;;
    esac
done

_DIRS=(android ios web windows linux macos build .dart_tool .idea)
_FILES=(.metadata .flutter-plugins .flutter-plugins-dependencies .packages pubspec.lock)

_clean_one() {
    local dir="$1" item
    echo
    echo "[clean] === $dir"

    for item in "${_DIRS[@]}"; do
        [ -e "$dir/$item" ] || continue
        if [ "$_LIST" -eq 1 ]; then
            echo "[list] would remove dir  : $dir/$item"
        else
            echo "[clean] removing dir  : $dir/$item"
            rm -rf "$dir/$item"
        fi
    done

    for item in "${_FILES[@]}"; do
        [ -e "$dir/$item" ] || continue
        if [ "$_LIST" -eq 1 ]; then
            echo "[list] would remove file : $dir/$item"
        else
            echo "[clean] removing file : $dir/$item"
            rm -f "$dir/$item"
        fi
    done

    for item in "$dir"/*.iml; do
        [ -e "$item" ] || continue
        if [ "$_LIST" -eq 1 ]; then
            echo "[list] would remove file : $item"
        else
            echo "[clean] removing file : $item"
            rm -f "$item"
        fi
    done
}

if [ -z "$_TARGET" ]; then
    for d in "$_ROOT"/example*/; do
        [ -d "$d" ] && _clean_one "${d%/}"
    done
else
    case "$_TARGET" in
        /*) _ABS="$_TARGET" ;;
        *)  _ABS="$_ROOT/$_TARGET" ;;
    esac
    if [ ! -d "$_ABS" ]; then
        echo "[clean] ERROR: directory not found: $_ABS"
        exit 1
    fi
    _clean_one "$_ABS"
fi

echo
echo "[clean] Done."
exit 0
