#!/usr/bin/env bash
# ============================================================
#  example3/run-chrome.sh
#  Run the current Flutter project in the Chrome browser.
#
#  REQUIRES: common/bootstrap.sh has been run (Flutter Web enabled)
#            and Chrome / Chromium is installed.
# ============================================================

set -u
_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
# shellcheck source=../common/env.sh
source "$_SCRIPT_DIR/../common/env.sh"
cd "$_SCRIPT_DIR" || exit 1

echo
echo "[run-chrome] Running flutter run -d chrome ..."
echo "             First run downloads the Chrome engine (~2~5 minutes)."
flutter run -d chrome
exit $?
