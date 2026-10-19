#!/usr/bin/env bash
# ============================================================
#  common/env.sh  --  Load Flutter / Android / Java into PATH (Linux / macOS)
#
#  USAGE (must be sourced in the same shell):
#      source common/env.sh
#      flutter --version
#      adb devices
#      javac -version
#
#  EXPECTED INSTALL PATHS (override with VIBE_FLUTTER_HOME /
#  VIBE_ANDROID_HOME if you installed them elsewhere):
#      Flutter SDK : ~/Android/FlutterSDK
#      Android SDK : ~/Android/Sdk
#      JDK 17+     : auto-detected, or ~/Android/jdk-17
#
#  This script always succeeds (exit 0).  Sourcing it twice only
#  adds duplicate PATH entries, which bash handles fine.
# ============================================================

_VIBE_ENV_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

_FLUTTER_HOME="${VIBE_FLUTTER_HOME:-$HOME/Android/FlutterSDK}"
_ANDROID_HOME="${VIBE_ANDROID_HOME:-$HOME/Android/Sdk}"

export FLUTTER_HOME="$_FLUTTER_HOME"
export ANDROID_HOME="$_ANDROID_HOME"
export ANDROID_SDK_ROOT="$_ANDROID_HOME"

# China network mirrors (keep reachable when googleapis.com is blocked).
# Flutter engine artifacts only live on storage.googleapis.com, so point the
# engine download base at the official China mirror. PUB_HOSTED_URL mirrors
# pub.dev for `flutter pub get`.
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://storage.flutter-io.cn}"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"

# Try to find an installed JDK 17+ (silent, no download).
# find-java.sh prints ONLY the JAVA_HOME path on stdout.
_VIBE_JAVA_HOME=""
if [ -f "$_VIBE_ENV_DIR/find-java.sh" ]; then
    _VIBE_JAVA_HOME="$(bash "$_VIBE_ENV_DIR/find-java.sh" 2>/dev/null)"
fi
if [ -n "$_VIBE_JAVA_HOME" ]; then
    export JAVA_HOME="$_VIBE_JAVA_HOME"
fi

# Prepend tool folders to PATH (duplicates are harmless).
case ":$PATH:" in
    *":$_FLUTTER_HOME/bin:"*) ;;
    *) PATH="$_FLUTTER_HOME/bin:$PATH" ;;
esac
case ":$PATH:" in
    *":$_ANDROID_HOME/platform-tools:"*) ;;
    *) PATH="$_ANDROID_HOME/platform-tools:$PATH" ;;
esac
case ":$PATH:" in
    *":$_ANDROID_HOME/emulator:"*) ;;
    *) PATH="$_ANDROID_HOME/emulator:$PATH" ;;
esac
case ":$PATH:" in
    *":$_ANDROID_HOME/cmdline-tools/latest/bin:"*) ;;
    *) PATH="$_ANDROID_HOME/cmdline-tools/latest/bin:$PATH" ;;
esac
if [ -n "$_VIBE_JAVA_HOME" ]; then
    case ":$PATH:" in
        *":$_VIBE_JAVA_HOME/bin:"*) ;;
        *) PATH="$_VIBE_JAVA_HOME/bin:$PATH" ;;
    esac
fi
export PATH

# Tool existence checks (warnings only, do not affect exit code).
if [ ! -x "$_FLUTTER_HOME/bin/flutter" ]; then
    echo "[env][warn] Flutter SDK not found at: $_FLUTTER_HOME/bin/flutter" >&2
fi
if [ ! -x "$_ANDROID_HOME/platform-tools/adb" ]; then
    echo "[env][warn] adb not found at: $_ANDROID_HOME/platform-tools/adb" >&2
fi
if [ ! -x "$_ANDROID_HOME/emulator/emulator" ]; then
    echo "[env][warn] emulator not found at: $_ANDROID_HOME/emulator/emulator" >&2
fi
if [ ! -x "$_ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
    echo "[env][hint] cmdline-tools not ready at: $_ANDROID_HOME/cmdline-tools/latest/bin/" >&2
    echo "           Run common/bootstrap.sh to auto-fix the layout." >&2
fi
if [ -z "$_VIBE_JAVA_HOME" ]; then
    echo "[env][hint] JDK 17+ not detected. Run common/bootstrap.sh to auto-install." >&2
fi

# Only print the summary when this file is executed, not when sourced
# by the other scripts (keeps their output clean).
if [ "${BASH_SOURCE[0]:-$0}" = "$0" ]; then
    echo
    echo "[env] FLUTTER_HOME=$FLUTTER_HOME"
    echo "[env] ANDROID_HOME=$ANDROID_HOME"
    echo "[env] JAVA_HOME   =${JAVA_HOME:-}"
    echo "[env] You can now run: flutter / adb / emulator / sdkmanager / java"
    echo
fi
