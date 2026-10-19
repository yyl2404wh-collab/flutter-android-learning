# ============================================================
#  common/show-doctor.ps1
#  Run `flutter doctor` and downgrade OPTIONAL failures to a
#  yellow "[!]" line, so learners do not mistake missing Chrome
#  or Visual Studio for a broken Android setup.
#
#  OPTIONAL checks for this course (Android + Web only):
#      Chrome            -> only needed for run-chrome
#      Visual Studio     -> only needed for Windows desktop apps
#      Linux toolchain   -> only needed for Linux desktop apps
#      Xcode / CocoaPods -> only needed for iOS / macOS apps
#
#  All other checks are printed unchanged.
#
#  USAGE (called by bootstrap.bat):
#      powershell -NoProfile -ExecutionPolicy Bypass -File show-doctor.ps1
# ============================================================

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

$lines = @(& flutter doctor 2>&1)
$skipDetails = $false
$hardFail = $false

foreach ($raw in $lines) {
    $line = [string]$raw
    $indented = $line -match '^\s'

    if ($skipDetails) {
        # Detail lines of a replaced check are indented; a blank line
        # also belongs to the section. Stop skipping at the next header.
        if ($indented -or $line.Trim().Length -eq 0) { continue }
        $skipDetails = $false
    }

    # Doctor uses [OK] / [X] / [!] markers. Treat anything that is not a
    # success marker as a failure for the optional checks below.
    $looksLikeFailure = ($line -match '^\s*\[[^\]]+\]') -and ($line -notmatch '[\u2713\u2714\u221A]')

    if ($looksLikeFailure) {
        if ($line -match 'Chrome - develop for the web') {
            Write-Output '[!] Chrome - optional: not found (only needed for run-chrome)'
            $skipDetails = $true
            continue
        }
        if ($line -match 'Visual Studio - develop Windows apps') {
            Write-Output '[!] Visual Studio - optional: not found (not needed for this course)'
            $skipDetails = $true
            continue
        }
        if ($line -match 'Linux toolchain - develop for Linux desktop') {
            Write-Output '[!] Linux toolchain - optional: not found (desktop builds are not part of this course)'
            $skipDetails = $true
            continue
        }
        if ($line -match 'Xcode - develop for iOS and macOS' -or $line -match 'CocoaPods') {
            Write-Output '[!] Xcode / CocoaPods - optional: not found (iOS builds are not part of this course)'
            $skipDetails = $true
            continue
        }
        $hardFail = $true
    }

    # If every reported issue was optional, replace the scary summary line.
    if (-not $hardFail -and $line -match 'Doctor found issues in') {
        Write-Output '[!] Doctor found only optional issues; see the [!] lines above.'
        continue
    }

    Write-Output $line
}

Write-Output ''
Write-Output '[doctor] Items marked [!] are optional for this course.'
Write-Output '[doctor] Only "Android toolchain" must be OK for Android builds.'
