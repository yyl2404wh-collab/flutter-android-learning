#!/usr/bin/env bash
# ============================================================
#  common/bootstrap.sh  --  one-shot dev environment setup (Linux / macOS)
#
#  PREREQUISITES (only 2 things to download by hand):
#      1) Flutter SDK            -> ~/Android/FlutterSDK
#      2) Commandline Tools      -> ~/Android/Sdk/cmdline-tools/
#      3) JDK 17+                -> auto-installed by this script
#
#  This script auto-completes the rest:
#    [0]   Configure Gradle Aliyun mirror (global ~/.gradle/init.gradle)
#    [1/7] Install JDK 17+ (auto-detect, or download Temurin)
#    [2/7] Fix cmdline-tools layout (require latest/bin/sdkmanager)
#    [3/7] Accept Android SDK licenses (pre-write hash files)
#    [4/7] Install platform-tools / emulator / platform / build-tools / image
#    [5/7] Create emulator flutter_avd
#    [6/7] Enable Flutter Web
#    [7/7] Run flutter doctor for verification
#
#  USAGE:
#      bash common/bootstrap.sh
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

_ERR=0

echo
echo "=========================================================="
echo "  Flutter / Android dev environment setup (Linux / macOS)"
echo "=========================================================="
echo

# ------------------------------------------------------------
#  Configure Gradle Aliyun mirror (default for this machine)
#    Copy common/gradle/init.gradle to the user Gradle home so
#    that `flutter build` / `flutter run` resolve Maven / Google
#    deps from Aliyun first.  This is a global setting and is
#    NOT overwritten by `flutter create`.
# ------------------------------------------------------------
echo "Configuring Gradle Aliyun mirror ..."
_GRADLE_HOME="${GRADLE_USER_HOME:-$HOME/.gradle}"
if mkdir -p "$_GRADLE_HOME" && cp -f "$_SCRIPT_DIR/gradle/init.gradle" "$_GRADLE_HOME/init.gradle"; then
    echo "      Wrote $_GRADLE_HOME/init.gradle"
else
    echo "[WARN] Could not write Gradle init script. Aliyun mirror will not apply."
    _ERR=1
fi

# ------------------------------------------------------------
#  Pre-fetch the Gradle distribution (China network workaround)
#    The Gradle wrapper always downloads from services.gradle.org,
#    which is often unreachable here.  Download the same zip from
#    a mirror into the wrapper cache so the wrapper finds it
#    locally and never touches the network.
# ------------------------------------------------------------
echo "Pre-fetching Gradle distribution ..."
_GRADLE_UTILS="$FLUTTER_HOME/packages/flutter_tools/lib/src/android/gradle_utils.dart"
_GRADLE_VER="$(sed -n "s/^const templateDefaultGradleVersion = '\([^']*\)'.*/\1/p" "$_GRADLE_UTILS" 2>/dev/null | head -n 1)"
_GRADLE_VER="${_GRADLE_VER:-9.3.1}"
_GRADLE_URL="https://services.gradle.org/distributions/gradle-${_GRADLE_VER}-all.zip"
_GRADLE_HASH=""
if command -v python3 >/dev/null 2>&1; then
    _GRADLE_HASH="$(python3 - "$_GRADLE_URL" <<'PY'
import hashlib
import sys

n = int.from_bytes(hashlib.md5(sys.argv[1].encode()).digest(), "big")
digits = "0123456789abcdefghijklmnopqrstuvwxyz"
out = ""
while n:
    out = digits[n % 36] + out
    n //= 36
print(out or "0")
PY
)"
fi

if [ -z "$_GRADLE_HASH" ]; then
    echo "      [WARN] python3 not found; cannot pre-fetch Gradle. The wrapper will download it."
elif [ -d "$_GRADLE_HOME/wrapper/dists/gradle-${_GRADLE_VER}-all/$_GRADLE_HASH/gradle-${_GRADLE_VER}" ]; then
    echo "      Gradle ${_GRADLE_VER} already unpacked. Skipping."
elif [ -f "$_GRADLE_HOME/wrapper/dists/gradle-${_GRADLE_VER}-all/$_GRADLE_HASH/gradle-${_GRADLE_VER}-all.zip" ]; then
    echo "      Gradle ${_GRADLE_VER} zip already cached. Skipping."
elif curl -fsIL --max-time 20 "$_GRADLE_URL" >/dev/null 2>&1; then
    echo "      services.gradle.org is reachable. Skipping prefetch."
else
    _DIST_DIR="$_GRADLE_HOME/wrapper/dists/gradle-${_GRADLE_VER}-all/$_GRADLE_HASH"
    mkdir -p "$_DIST_DIR"
    rm -f "$_DIST_DIR"/*.part "$_DIST_DIR"/*.lck 2>/dev/null
    _OK=0
    for _MIRROR in \
        "https://mirrors.cloud.tencent.com/gradle/gradle-${_GRADLE_VER}-all.zip" \
        "https://mirrors.huaweicloud.com/gradle/gradle-${_GRADLE_VER}-all.zip"; do
        echo "      Downloading from $_MIRROR ..."
        if curl -fL --retry 3 --connect-timeout 20 -o "$_DIST_DIR/gradle-${_GRADLE_VER}-all.zip" "$_MIRROR"; then
            _OK=1
            break
        fi
        rm -f "$_DIST_DIR/gradle-${_GRADLE_VER}-all.zip"
    done
    if [ "$_OK" -eq 1 ]; then
        echo "      Cached for the Gradle wrapper."
    else
        echo "      [WARN] Could not pre-fetch Gradle. The build will retry the official URL."
    fi
fi
echo

_CMDLINE="$ANDROID_HOME/cmdline-tools"
_SDKMANAGER="$_CMDLINE/latest/bin/sdkmanager"
_AVDMANAGER="$_CMDLINE/latest/bin/avdmanager"

# ------------------------------------------------------------
#  Step 1: ensure JDK 17+ (auto-detect, or download Temurin 17)
# ------------------------------------------------------------
echo "[1/7] Ensuring JDK 17+ ..."
_JAVA_HOME_FOUND="$(bash "$_SCRIPT_DIR/install-jdk.sh")"
if [ -z "$_JAVA_HOME_FOUND" ] || [ ! -x "$_JAVA_HOME_FOUND/bin/java" ]; then
    echo "[ERROR] Could not install or find JDK 17+. See messages above."
    _ERR=1
    echo
    echo "=========================================================="
    echo "  Setup aborted."
    echo "=========================================================="
    exit 1
fi
export JAVA_HOME="$_JAVA_HOME_FOUND"
case ":$PATH:" in
    *":$JAVA_HOME/bin:"*) ;;
    *) PATH="$JAVA_HOME/bin:$PATH" ;;
esac
export PATH
echo "      Found / installed at: $JAVA_HOME"
echo

# ------------------------------------------------------------
#  Step 2: fix cmdline-tools layout
#    Expected: $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager
# ------------------------------------------------------------
echo "[2/7] Checking cmdline-tools layout ..."
if [ -x "$_SDKMANAGER" ]; then
    echo "      Already in latest/bin/ layout. Skipping."
elif [ -x "$_CMDLINE/bin/sdkmanager" ]; then
    echo "      Found sdkmanager under $_CMDLINE/bin/,"
    echo "      sdkmanager requires latest/bin/. Auto-fixing ..."
    bash "$_SCRIPT_DIR/fix-cmdline-tools.sh" "$ANDROID_HOME"
    if [ ! -x "$_SDKMANAGER" ]; then
        echo "[ERROR] sdkmanager still missing. Please check: $_CMDLINE"
        _ERR=1
        echo
        echo "=========================================================="
        echo "  Setup aborted."
        echo "=========================================================="
        exit 1
    fi
else
    echo "[ERROR] sdkmanager not found. Please ensure cmdline-tools is at:"
    echo "       $_CMDLINE"
    _ERR=1
    echo
    echo "=========================================================="
    echo "  Setup aborted."
    echo "=========================================================="
    exit 1
fi
echo

# ------------------------------------------------------------
#  Step 3: accept Android SDK licenses
#    Pre-write license files to skip "y/N" interaction, then
#    also pipe "y" through sdkmanager --licenses (newer tools
#    check a few extra hashes).
# ------------------------------------------------------------
echo "[3/7] Configuring Android SDK licenses ..."
mkdir -p "$ANDROID_HOME/licenses"
printf '%s\n%s\n%s\n' \
    "8933bad161af4178b1185d1a37fbf41ea5269c55" \
    "d56f5187479451eabf01fb78af6dfcb131a6481e" \
    "24333f8a63b6825ea9c5514f83c2829b004d1fee" \
    > "$ANDROID_HOME/licenses/android-sdk-license"
printf '%s\n' "84831b9409646a918e30573bab4c9c91346d8abd" \
    > "$ANDROID_HOME/licenses/android-sdk-preview-license"
printf '%s\n' "d975f751698a77b662f1254ddbeed3901e976f5a" \
    > "$ANDROID_HOME/licenses/intel-android-extra-license"
yes 2>/dev/null | "$_SDKMANAGER" --sdk_root="$ANDROID_HOME" --licenses >/dev/null 2>&1
echo "      License files written."
echo

# ------------------------------------------------------------
#  Step 4: install required SDK components
#    Flutter 3.47 templates use compileSdk 36, so install
#    platform 36 + build-tools 36.0.0.  The system image must
#    match the host CPU (x86_64 or arm64).
# ------------------------------------------------------------
case "$(uname -m)" in
    x86_64|amd64)  _ABI="x86_64" ;;
    aarch64|arm64) _ABI="arm64-v8a" ;;
    *)
        echo "[WARN] Unknown CPU architecture $(uname -m); using x86_64 image."
        _ABI="x86_64"
        ;;
esac
_SYSIMG="system-images;android-36;google_apis;$_ABI"

echo "[4/7] Installing Android platform and build tools ..."
echo "      (First-time install: 3~10 minutes, please wait)"
"$_SDKMANAGER" --sdk_root="$ANDROID_HOME" \
    "platform-tools" \
    "emulator" \
    "platforms;android-36" \
    "build-tools;36.0.0" \
    "$_SYSIMG"
if [ $? -ne 0 ]; then
    echo "[WARN] Component install failed. See log above. Manual retry:"
    echo "       \"$_SDKMANAGER\" \"platform-tools\" \"emulator\" \\"
    echo "           \"platforms;android-36\" \"build-tools;36.0.0\" \"$_SYSIMG\""
    _ERR=1
fi
if [ ! -d "$ANDROID_HOME/platforms/android-36" ]; then
    echo "[ERROR] platforms;android-36 is still missing after install."
    echo "        Common causes: dl.google.com unreachable, or an outdated"
    echo "        cmdline-tools that does not know android-36."
    _ERR=1
fi
echo

# ------------------------------------------------------------
#  Step 5: create AVD emulator
#    Some system images do not ship devices.xml and avdmanager
#    prints "Could not load devices.xml" - harmless.  We verify
#    the real outcome via `emulator -list-avds`.
# ------------------------------------------------------------
echo "[5/7] Creating emulator flutter_avd ..."
_AVD_EXISTS=0
if "$ANDROID_HOME/emulator/emulator" -list-avds 2>/dev/null | grep -qx "flutter_avd"; then
    _AVD_EXISTS=1
fi
if [ "$_AVD_EXISTS" -eq 1 ]; then
    echo "      flutter_avd already exists. Skipping."
else
    echo "      Note: a \"Could not load devices.xml\" message from avdmanager"
    echo "      is harmless for this system image - the AVD is still created."
    echo "no" | "$_AVDMANAGER" create avd -n flutter_avd -k "$_SYSIMG" -d pixel_5 --force >/dev/null 2>&1
    if "$ANDROID_HOME/emulator/emulator" -list-avds 2>/dev/null | grep -qx "flutter_avd"; then
        echo "      flutter_avd created."
    else
        echo "[WARN] AVD creation failed. Manual retry:"
        echo "       echo no | \"$_AVDMANAGER\" create avd -n flutter_avd -k \"$_SYSIMG\" -d pixel_5"
        _ERR=1
    fi
fi
if [ "$(uname -s)" = "Linux" ] && [ ! -r /dev/kvm ]; then
    echo "[WARN] /dev/kvm is not readable: the emulator will be very slow."
    echo "       Fix with: sudo usermod -aG kvm \$USER   (then log out / log in)"
fi
if [ "$(uname -s)" = "Darwin" ]; then
    echo "      macOS: the emulator uses Hypervisor.framework (no KVM needed)."
fi
echo

# ------------------------------------------------------------
#  Step 6: make Flutter use this SDK, then enable Flutter Web
#    `flutter config --android-sdk` takes precedence over
#    ANDROID_HOME, so a stale value from an older setup cannot
#    make `flutter doctor` inspect a different SDK folder.
# ------------------------------------------------------------
echo "[6/7] Pointing Flutter at the SDK and enabling Web ..."
flutter config --android-sdk "$ANDROID_HOME"
flutter config --enable-web
echo

# ------------------------------------------------------------
#  Step 7: accept Flutter-visible Android licenses, then verify
# ------------------------------------------------------------
echo "[7/7] Accepting Android licenses + flutter doctor verification ..."
echo
yes 2>/dev/null | flutter doctor --android-licenses >/dev/null 2>&1

# show-doctor.sh prints optional checks (Chrome / Visual Studio /
# desktop toolchains) as [!] instead of a red error.
bash "$_SCRIPT_DIR/show-doctor.sh"

echo
echo "=========================================================="
if [ "$_ERR" -ne 0 ]; then
    echo "  Some steps reported issues. Please retry manually"
    echo "  per the hints above. This script is idempotent."
    echo "=========================================================="
    exit 1
fi

echo "  Setup succeeded!"
echo
echo "  Next steps:"
echo "    1. Init first example:  bash common/setup-example.sh example1"
echo "    2. Run on emulator:     bash common/start-emulator.sh"
echo "                            bash example1/run-emulator.sh"
echo "    3. Run on Chrome:       bash example1/run-chrome.sh"
echo "=========================================================="
exit 0
