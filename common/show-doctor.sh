#!/usr/bin/env bash
# ============================================================
#  common/show-doctor.sh
#  Run `flutter doctor` and downgrade OPTIONAL failures to a
#  yellow "[!]" line, so learners do not mistake missing Chrome
#  or desktop toolchains for a broken Android setup.
#
#  OPTIONAL checks for this course (Android + Web only):
#      Chrome            -> only needed for run-chrome
#      Visual Studio     -> only needed for Windows desktop apps
#      Linux toolchain   -> only needed for Linux desktop apps
#      Xcode / CocoaPods -> only needed for iOS / macOS apps
#
#  USAGE:
#      bash common/show-doctor.sh
# ============================================================

set -u

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=env.sh
source "$_SCRIPT_DIR/env.sh"

# The success marker is passed in so this file stays pure ASCII.
_OK_MARK="$(printf '\342\234\223')"
flutter doctor | awk -v ok="$_OK_MARK" '
{
    line = $0
    if (skip) {
        if (line ~ /^[ \t]/ || line ~ /^[ \t]*$/) next
        skip = 0
    }
    is_fail = (line ~ /^[ \t]*\[[^]]+\]/) && (index(line, ok) == 0)
    if (is_fail) {
        if (line ~ /Chrome - develop for the web/) {
            print "[!] Chrome - optional: not found (only needed for run-chrome)"
            skip = 1; next
        }
        if (line ~ /Visual Studio - develop Windows apps/) {
            print "[!] Visual Studio - optional: not found (not needed for this course)"
            skip = 1; next
        }
        if (line ~ /Linux toolchain - develop for Linux desktop/) {
            print "[!] Linux toolchain - optional: not found (desktop builds are not part of this course)"
            skip = 1; next
        }
        if (line ~ /Xcode - develop for iOS and macOS/ || line ~ /CocoaPods/) {
            print "[!] Xcode / CocoaPods - optional: not found (iOS builds are not part of this course)"
            skip = 1; next
        }
        hard_fail = 1
    }
    if (line ~ /Doctor found issues in/ && hard_fail == 0) {
        print "[!] Doctor found only optional issues; see the [!] lines above."
        next
    }
    print
}
END {
    print ""
    print "[doctor] Items marked [!] are optional for this course."
    print "[doctor] Only \"Android toolchain\" must be OK for Android builds."
}'
