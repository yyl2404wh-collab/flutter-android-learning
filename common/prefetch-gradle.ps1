# ============================================================
#  common/prefetch-gradle.ps1
#  Cache the Gradle distribution used by the current Flutter
#  template, working around unreachable services.gradle.org.
#
#  WHY:
#    The Gradle wrapper always downloads its distribution from
#    services.gradle.org. In mainland China that host often
#    times out, so `flutter build` / `flutter run` fail before
#    Gradle even starts. This script downloads the SAME zip
#    from a mirror into the exact wrapper cache folder, so the
#    wrapper finds it locally and never touches the network.
#    No project file is modified.
#
#  USAGE (called automatically by bootstrap.bat):
#      powershell -NoProfile -ExecutionPolicy Bypass -File prefetch-gradle.ps1
#
#  OUTPUT: progress messages go to STDERR. Exit code is always
#          0 (best effort: a failure only means the wrapper
#          will try the official URL itself).
# ============================================================

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Numerics -ErrorAction SilentlyContinue

function Say {
    param([string]$msg)
    [Console]::Error.WriteLine($msg)
}

$flutterHome = $env:FLUTTER_HOME
if (-not $flutterHome) { $flutterHome = 'D:\Android\FlutterSDK' }

$gradleHome = $env:GRADLE_USER_HOME
if (-not $gradleHome) {
    if ($env:USERPROFILE) {
        $gradleHome = Join-Path $env:USERPROFILE '.gradle'
    } else {
        $gradleHome = Join-Path $HOME '.gradle'
    }
}

# ---- 1) Which Gradle version does this Flutter template use? ----
$ver = '9.3.1'
$utils = Join-Path $flutterHome 'packages\flutter_tools\lib\src\android\gradle_utils.dart'
if (Test-Path -LiteralPath $utils) {
    $m = Select-String -LiteralPath $utils -Pattern "templateDefaultGradleVersion = '([^']+)'" | Select-Object -First 1
    if ($m) { $ver = $m.Matches[0].Groups[1].Value }
}
Say "[prefetch-gradle] Flutter template Gradle version: $ver"

$url = "https://services.gradle.org/distributions/gradle-$ver-all.zip"

# ---- 2) Compute the wrapper cache folder name ----
# Gradle uses Base36(BigInteger(MD5(distributionUrl))).
$md5 = [System.Security.Cryptography.MD5]::Create()
$bytes = $md5.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($url))
$md5.Dispose()
$hex = -join ($bytes | ForEach-Object { $_.ToString('x2') })
$n = [System.Numerics.BigInteger]::Parse('0' + $hex, [System.Globalization.NumberStyles]::AllowHexSpecifier)

$digits = '0123456789abcdefghijklmnopqrstuvwxyz'
$hash = ''
if ($n -eq 0) {
    $hash = '0'
}
while ($n -gt 0) {
    $rem = [int]([System.Numerics.BigInteger]::Remainder($n, 36))
    $hash = $digits.Substring($rem, 1) + $hash
    $n = [System.Numerics.BigInteger]::Divide($n, 36)
}

$distRoot = Join-Path $gradleHome "wrapper\dists\gradle-$ver-all\$hash"
$unpacked = Join-Path $distRoot "gradle-$ver"
$zipPath = Join-Path $distRoot "gradle-$ver-all.zip"

Say "[prefetch-gradle] Cache folder: $distRoot"

if (Test-Path -LiteralPath $unpacked) {
    Say "[prefetch-gradle] Already unpacked. Skipping."
    exit 0
}
if (Test-Path -LiteralPath $zipPath) {
    Say "[prefetch-gradle] Zip already cached. Skipping."
    exit 0
}

# ---- 3) Is the official host reachable? ----
$reachable = $false
try {
    $resp = Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing -TimeoutSec 15
    if ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 400) { $reachable = $true }
} catch {
    $reachable = $false
}
if ($reachable) {
    Say "[prefetch-gradle] services.gradle.org is reachable. Skipping prefetch."
    exit 0
}
Say "[prefetch-gradle] services.gradle.org is unreachable. Using a mirror ..."

# ---- 4) Download from a mirror into the wrapper cache ----
New-Item -ItemType Directory -Path $distRoot -Force | Out-Null
Get-ChildItem -LiteralPath $distRoot -Filter '*.part' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath $distRoot -Filter '*.lck' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

$mirrors = @(
    "https://mirrors.cloud.tencent.com/gradle/gradle-$ver-all.zip",
    "https://mirrors.huaweicloud.com/gradle/gradle-$ver-all.zip"
)

$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
foreach ($mirror in $mirrors) {
    Say "[prefetch-gradle] Downloading from $mirror ..."
    if (Test-Path -LiteralPath $zipPath) {
        Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue
    }
    $ok = $false
    if (Test-Path -LiteralPath $curl) {
        & $curl -fL --retry 3 --connect-timeout 20 -o $zipPath $mirror
        if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $zipPath)) { $ok = $true }
    } else {
        try {
            Invoke-WebRequest -Uri $mirror -OutFile $zipPath -UseBasicParsing
            if (Test-Path -LiteralPath $zipPath) { $ok = $true }
        } catch {
            $ok = $false
        }
    }
    if ($ok) {
        Say "[prefetch-gradle] Cached: $zipPath"
        exit 0
    }
}

Say "[prefetch-gradle][WARN] Could not pre-fetch Gradle."
Say "[prefetch-gradle][WARN] The wrapper will retry the official URL at build time."
exit 0
