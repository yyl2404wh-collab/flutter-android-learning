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
#  IMPORTANT (Windows encoding):
#      Flutter writes UTF-8. Windows PowerShell 5.1 normally decodes
#      native command output with the console code page (GBK on a
#      zh-CN system), which turns [OK] into mojibake. We run the
#      command through cmd.exe and decode its stdout as UTF-8
#      explicitly, then print console-safe [v] / [X] symbols.
#
#  USAGE (called by bootstrap.bat / doctor.bat):
#      powershell -NoProfile -ExecutionPolicy Bypass -File show-doctor.ps1
# ============================================================

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

function Get-DoctorLines {
    $shell = $env:ComSpec
    if (-not $shell) { $shell = 'cmd.exe' }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $shell
    $psi.Arguments = '/d /c flutter doctor 2>&1'
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $false
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $p = [System.Diagnostics.Process]::Start($psi)
    $text = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    return @($text -split '\r?\n')
}

$checkMark = [string]([char]0x2713)
$heavyCheck = [string]([char]0x2714)
$altCheck = [string]([char]0x221A)
$crossMark = [string]([char]0x2717)

$lines = Get-DoctorLines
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

    # Print console-safe symbols: check mark -> v-like sqrt sign, cross -> X.
    $safe = $line.Replace($checkMark, $altCheck)
    $safe = $safe.Replace($crossMark, 'X')
    $safe = $safe.Replace($heavyCheck, $altCheck)
    Write-Output $safe
}

Write-Output ''
Write-Output '[doctor] Items marked [!] are optional for this course.'
Write-Output '[doctor] Only "Android toolchain" must be OK for Android builds.'
