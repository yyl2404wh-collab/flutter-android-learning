#!/usr/bin/env bash
# ============================================================
#  common/install-jdk.sh
#  Ensure JDK 17+ is available on Linux / macOS.
#
#    1) Detect an existing JDK 17+ (see find-java.sh).
#    2) If not found, download Eclipse Temurin JDK 17 LTS and
#       extract it under ~/Android/jdk-17 (override with
#       VIBE_JDK_HOME).  The nested version folder is kept, the
#       same way install-jdk.ps1 does it on Windows.
#
#  OUTPUT: the final JAVA_HOME path on STDOUT (single line only).
#          ALL progress / diagnostics go to STDERR.
#  EXIT:   0 on success, 1 on failure.
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
_INSTALL_ROOT="${VIBE_JDK_HOME:-$HOME/Android/jdk-17}"

_say() {
    echo "$@" >&2
}

# ---- Step 1: detect an existing JDK 17+ ----
_say "[install-jdk] Detecting existing JDK 17+ ..."
_detected="$(bash "$_SCRIPT_DIR/find-java.sh" 2>/dev/null)"
if [ -n "$_detected" ]; then
    _say "[install-jdk] Found: $_detected"
    echo "$_detected"
    exit 0
fi

_say "[install-jdk] No JDK 17+ detected. Downloading Eclipse Temurin 17 LTS ..."
_say "[install-jdk]   Install target: $_INSTALL_ROOT"

# ---- Step 2: download ----
case "$(uname -s)" in
    Linux)  _OS="linux" ;;
    Darwin) _OS="mac" ;;
    *)
        _say "[install-jdk][ERROR] Unsupported operating system: $(uname -s)"
        exit 1
        ;;
esac

case "$(uname -m)" in
    x86_64|amd64)  _ARCH="x64" ;;
    aarch64|arm64) _ARCH="aarch64" ;;
    *)
        _say "[install-jdk][ERROR] Unsupported CPU architecture: $(uname -m)"
        exit 1
        ;;
esac

if ! command -v curl >/dev/null 2>&1; then
    _say "[install-jdk][ERROR] curl is required. Install it with:"
    _say "    sudo apt install curl      (Debian / Ubuntu)"
    _say "    brew install curl          (macOS)"
    exit 1
fi

_say "[install-jdk] Checking network (api.adoptium.net) ..."
if ! curl -fsI --max-time 15 "https://api.adoptium.net" >/dev/null 2>&1; then
    _say "[install-jdk][ERROR] Cannot reach https://api.adoptium.net"
    _say "[install-jdk] Manual install instead:"
    _say "    sudo apt install openjdk-17-jdk    (Debian / Ubuntu)"
    _say "    brew install openjdk@17            (macOS)"
    _say "    Then re-run common/bootstrap.sh"
    exit 1
fi

_URL="https://api.adoptium.net/v3/binary/latest/17/ga/${_OS}/${_ARCH}/jdk/hotspot/normal/eclipse?project=jdk"
_TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/vibe-jdk.XXXXXX")"
_TARBALL="$_TMP_DIR/temurin-jdk17.tar.gz"
trap 'rm -rf "$_TMP_DIR"' EXIT

_say "[install-jdk] Downloading ~190MB (curl shows progress below) ..."
if ! curl -fL --retry 3 --connect-timeout 20 -o "$_TARBALL" "$_URL"; then
    _say "[install-jdk][ERROR] Download failed."
    exit 1
fi
_say "[install-jdk] Download complete."

# ---- Step 3: extract (staging, never destroy an existing install) ----
_say "[install-jdk] Extracting ..."
_STAGING="$_TMP_DIR/extract"
mkdir -p "$_STAGING"
if ! tar -xzf "$_TARBALL" -C "$_STAGING"; then
    _say "[install-jdk][ERROR] Extract failed."
    exit 1
fi

_NEW_DIR="$(find "$_STAGING" -maxdepth 1 -mindepth 1 -type d | head -n 1)"
if [ -z "$_NEW_DIR" ]; then
    _say "[install-jdk][ERROR] Nothing extracted."
    exit 1
fi

mkdir -p "$_INSTALL_ROOT"
_DEST="$_INSTALL_ROOT/$(basename "$_NEW_DIR")"
rm -rf "$_DEST"
mv "$_NEW_DIR" "$_DEST"

# ---- Step 4: verify ----
_VER="$("$_DEST/bin/java" -version 2>&1 | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p' | head -n 1)"
if [ -z "$_VER" ] || [ "$_VER" -lt 17 ]; then
    _say "[install-jdk][ERROR] Extracted JDK does not report version 17+ (got '${_VER:-?}')."
    exit 1
fi
_say "[install-jdk] Installed: $_DEST (Java $_VER)"

# The ONLY stdout line:
echo "$_DEST"
exit 0
