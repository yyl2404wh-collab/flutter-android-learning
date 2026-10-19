#!/usr/bin/env bash
# ============================================================
#  common/setup-example.sh
#  Run flutter create to generate android/ web/ platform dirs,
#  then restore pre-prepared course-specific files.
#
#  USAGE:
#      bash common/setup-example.sh                (current dir)
#      bash common/setup-example.sh example2       (target subdir)
#      bash common/setup-example.sh ~/apps/myapp   (absolute path)
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

_PROJ="${1:-.}"

if [ ! -d "$_PROJ" ]; then
    echo "[setup-example][ERROR] Directory not found: $_PROJ"
    exit 1
fi

_ABS="$(cd "$_PROJ" && pwd)"
_NAME="$(basename "$_ABS")"

if [ -z "$_NAME" ]; then
    echo "[setup-example][ERROR] Cannot resolve project name: $_PROJ"
    exit 1
fi

echo "[setup-example] Project dir: $_ABS"
echo "[setup-example] Project name: $_NAME"

cd "$_ABS" || exit 1

# Already initialized? Skip flutter create but still run pub get.
if [ -d "android" ] && [ -d "web" ]; then
    echo "[setup-example] android/ and web/ already exist. Skipping flutter create."
else
    # Back up course-specific files (flutter create may overwrite them)
    _BAK="$(mktemp -d "${TMPDIR:-/tmp}/vibe-setup.XXXXXX")"
    trap 'rm -rf "$_BAK"' EXIT
    for f in analysis_options.yaml README.md .gitignore; do
        [ -f "$f" ] && cp -f "$f" "$_BAK/"
    done

    echo "[setup-example] Running flutter create (generates android/, web/) ..."
    if ! flutter create --org com.example --project-name "$_NAME" --platforms=android,web .; then
        echo "[setup-example][ERROR] flutter create failed. See output above."
        echo "                       Common cause: Flutter not installed, or env.sh paths wrong."
        exit 1
    fi

    # Restore the files we backed up (if any)
    for f in analysis_options.yaml README.md .gitignore; do
        [ -f "$_BAK/$f" ] && cp -f "$_BAK/$f" "$f"
    done
fi

echo "[setup-example] Running flutter pub get ..."
if ! flutter pub get; then
    echo "[setup-example][ERROR] flutter pub get failed."
    exit 1
fi

echo "[setup-example] Done."
exit 0
