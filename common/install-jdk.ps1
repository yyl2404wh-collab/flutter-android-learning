# install-jdk.ps1 - Ensure JDK 17+ is available.
#   1) Detect an existing JDK 17+ on the system (inline, no nested powershell).
#   2) If not found, download Eclipse Temurin JDK 17 LTS (~190MB) and
#      extract it under D:\Android\jdk-17 (nested version folder is kept).
#
# Usage:
#     powershell -NoProfile -ExecutionPolicy Bypass -File install-jdk.ps1 [-InstallRoot D:\Android\jdk-17]
# Output: the final JAVA_HOME path to STDOUT (single line, nothing else).
#         ALL progress/diagnostics go to STDERR (shown in console, never
#         captured by the `for /f` loops in the calling .bat files).
# Exit:   0 on success, 1 on failure.
#
# NOTE: no nested `powershell` child process is spawned here - some
#       antivirus products block powershell-from-powershell launches.

param(
    [string]$InstallRoot = 'D:\Android\jdk-17'
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

function Say {
    param([string]$msg)
    [Console]::Error.WriteLine($msg)
}

function Get-JavaMajorVersion {
    param([string]$javaExe)
    if (-not (Test-Path -LiteralPath $javaExe)) { return 0 }
    try {
        $output = & $javaExe -version 2>&1 | Select-Object -First 1
        $line = [string]$output
        if ($line -match '"(\d+)\.') { return [int]$Matches[1] }
    } catch {}
    return 0
}

$commonRoots = @(
    'D:\Android\jdk-17',
    'D:\Android\jdk',
    'D:\Android\Java',
    'D:\Java',
    'D:\jdk',
    'D:\Android\AndroidStudio\jbr',
    'D:\Android\FlutterSDK\bin\cache\jdk',
    'C:\Program Files\Java',
    'C:\Program Files (x86)\Java',
    'C:\Program Files\Eclipse Adoptium',
    'C:\Program Files\Microsoft',
    'C:\Program Files\Amazon Corretto',
    'C:\Program Files\Azul Zulu',
    'C:\Program Files\BellSoft',
    'C:\Program Files\AdoptOpenJDK',
    'C:\Program Files\Temurin',
    'C:\Program Files\Android Studio\jbr',
    'C:\Program Files\Android Studio\jre',
    'C:\Program Files (x86)\Android Studio\jbr'
)

# ---- Step 1: inline detection ----
Say "[install-jdk] Detecting existing JDK 17+ ..."

$candidates = New-Object System.Collections.Generic.List[string]

foreach ($base in $commonRoots) {
    if (Test-Path -LiteralPath $base) {
        $candidates.Add($base)
        Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $candidates.Add($_.FullName)
        }
    }
}

# PATH scan
foreach ($dir in ($env:Path -split ';')) {
    if (-not $dir) { continue }
    if ($dir -notmatch '[\\/]$') { $dir = "$dir\" }
    if (Test-Path -LiteralPath "$($dir)java.exe") {
        $candidates.Add((Split-Path $dir -Parent))
    }
}

# Existing JAVA_HOME
if ($env:JAVA_HOME) { $candidates.Add($env:JAVA_HOME) }

Say "[install-jdk] $($candidates.Count) candidate path(s) to check"
$detected = $null
$detectedVer = 0
foreach ($cand in $candidates) {
    $javaExe = Join-Path $cand 'bin\java.exe'
    $javacExe = Join-Path $cand 'bin\javac.exe'
    if (-not (Test-Path -LiteralPath $javaExe)) { continue }
    # Android builds need a full JDK, not a JRE.
    if (-not (Test-Path -LiteralPath $javacExe)) {
        Say "[install-jdk]   $cand -> no javac.exe, skipped"
        continue
    }
    $ver = Get-JavaMajorVersion $javaExe
    Say "[install-jdk]   $cand -> Java $ver"
    # Prefer the smallest major >= 17 (17 / 21): some Gradle versions
    # used by older Flutter do not run on newer JDKs such as 25.
    if ($ver -ge 17 -and (-not $detected -or $ver -lt $detectedVer)) {
        $detected = $cand
        $detectedVer = $ver
    }
}

if ($detected) {
    Say "[install-jdk] Found: $detected"
    # The ONLY stdout line:
    Write-Output $detected
    exit 0
}

Say "[install-jdk] No JDK 17+ detected. Downloading Eclipse Temurin 17 LTS ..."
Say "[install-jdk]   Install target: $InstallRoot"

# ---- Step 2: download ----
Say "[install-jdk] Checking network (api.adoptium.net) ..."
$netOk = $false
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $null = Invoke-WebRequest -Uri 'https://api.adoptium.net' -UseBasicParsing -TimeoutSec 15
    $netOk = $true
} catch {
    Say "[install-jdk] ERROR: cannot reach https://api.adoptium.net : $($_.Exception.Message)"
}
if (-not $netOk) {
    Say "[install-jdk] Manual install instead:"
    Say "    1) Download from https://adoptium.net/temurin/releases/?version=17 (Windows x64 .zip)"
    Say "    2) Extract to $InstallRoot\"
    Say "    3) Re-run common\bootstrap.bat"
    exit 1
}

$tempZip = Join-Path $env:TEMP 'temurin-jdk17.zip'
$url = 'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk'

Say "[install-jdk] Downloading ~190MB (no progress bar by design) ..."
try {
    Invoke-WebRequest -Uri $url -OutFile $tempZip -UseBasicParsing
} catch {
    Say "[install-jdk] ERROR: download failed: $($_.Exception.Message)"
    exit 1
}
if (-not (Test-Path -LiteralPath $tempZip)) {
    Say "[install-jdk] ERROR: download produced no file."
    exit 1
}
Say "[install-jdk] Download complete: $([math]::Round((Get-Item $tempZip).Length / 1MB)) MB"

# ---- Step 3: extract (staging, never destroy an existing install) ----
Say "[install-jdk] Extracting ..."
$staging = "$InstallRoot-staging"
if (Test-Path -LiteralPath $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory -Path $staging -Force | Out-Null
try {
    Expand-Archive -Path $tempZip -DestinationPath $staging -Force
} catch {
    Say "[install-jdk] ERROR: extract failed: $($_.Exception.Message)"
    Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue
    exit 1
}
Remove-Item $tempZip -ErrorAction SilentlyContinue

$newDir = Get-ChildItem -LiteralPath $staging -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $newDir) {
    Say "[install-jdk] ERROR: nothing extracted."
    Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue
    exit 1
}

New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null
$dest = Join-Path $InstallRoot $newDir.Name
if (Test-Path -LiteralPath $dest) { Remove-Item $dest -Recurse -Force }
Move-Item -LiteralPath $newDir.FullName -Destination $dest
Remove-Item $staging -Recurse -Force -ErrorAction SilentlyContinue

# ---- Step 4: verify ----
$javaExe = Join-Path $dest 'bin\java.exe'
$ver = Get-JavaMajorVersion $javaExe
if ($ver -lt 17) {
    Say "[install-jdk] ERROR: extracted JDK does not report version 17+ (got $ver)."
    exit 1
}
Say "[install-jdk] Installed: $dest (Java $ver)"

# The ONLY stdout line:
Write-Output $dest
exit 0