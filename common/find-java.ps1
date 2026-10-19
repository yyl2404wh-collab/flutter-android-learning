# find-java.ps1 - Locate an existing JDK 17+ on the system.
# Usage:
#     powershell -NoProfile -ExecutionPolicy Bypass -File find-java.ps1 [-Quiet]
# Output: JAVA_HOME path to STDOUT if found, otherwise nothing.
#         Scan trace goes to STDERR (invisible to `for /f` capture).
# Exit:   0 if found, 1 if not found.
# NOTE:   Never print anything except the final path to STDOUT.

param(
    [switch]$Quiet
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

function Say {
    param([string]$msg)
    if (-not $Quiet) { [Console]::Error.WriteLine($msg) }
}

function Get-JavaMajorVersion {
    param([string]$javaExe)
    if (-not (Test-Path -LiteralPath $javaExe)) { return 0 }
    try {
        # java -version prints its version to STDERR; merge and parse.
        $output = & $javaExe -version 2>&1 | Select-Object -First 1
        $line = [string]$output
        # Examples: 'openjdk version "17.0.20.1" 2026-08-18'
        #           'java version "1.8.0_391"'
        if ($line -match '"(\d+)\.') { return [int]$Matches[1] }
    } catch {
        Say "  [find-java] version check failed for ${javaExe}: $($_.Exception.Message)"
    }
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

$found = @()

function Test-JdkCandidate {
    param([string]$dir)
    if (-not $dir) { return }
    $javaExe = Join-Path $dir 'bin\java.exe'
    $javacExe = Join-Path $dir 'bin\javac.exe'
    if (-not (Test-Path -LiteralPath $javaExe)) { return }
    # Android builds need a full JDK, not a JRE.
    if (-not (Test-Path -LiteralPath $javacExe)) {
        Say "  [find-java] candidate: $dir -> no javac.exe, skipped"
        return
    }
    $ver = Get-JavaMajorVersion $javaExe
    Say "  [find-java] candidate: $dir -> Java $ver"
    if ($ver -ge 17) {
        $script:found += [PSCustomObject]@{ Path = $dir; Version = $ver }
    }
}

Say "[find-java] scanning common install roots ..."
foreach ($base in $commonRoots) {
    if (Test-Path -LiteralPath $base) {
        # The root itself (e.g. ...\Android Studio\jbr)
        Test-JdkCandidate $base
        # One level of children (zip layouts like D:\Android\jdk-17\jdk-17.0.20.1+1)
        Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            Test-JdkCandidate $_.FullName
        }
    }
}

Say "[find-java] scanning PATH ..."
foreach ($dir in ($env:Path -split ';')) {
    if (-not $dir) { continue }
    if ($dir -notmatch '[\\/]$') { $dir = "$dir\" }
    $javaExe = "$($dir)java.exe"
    $javacExe = "$($dir)javac.exe"
    if ((Test-Path -LiteralPath $javaExe) -and (Test-Path -LiteralPath $javacExe)) {
        $jdkRoot = Split-Path $dir -Parent
        $ver = Get-JavaMajorVersion $javaExe
        Say "  [find-java] PATH hit: $javaExe -> Java $ver"
        if ($ver -ge 17 -and $jdkRoot) {
            $found += [PSCustomObject]@{ Path = $jdkRoot; Version = $ver }
        }
    }
}

# Also honour an existing JAVA_HOME env var if valid
if ($env:JAVA_HOME) {
    Say "[find-java] checking JAVA_HOME=$($env:JAVA_HOME) ..."
    Test-JdkCandidate $env:JAVA_HOME
}

if ($found.Count -gt 0) {
    # Prefer the smallest major version >= 17 (17 / 21), because some
    # Gradle versions used by older Flutter do not run on e.g. JDK 25.
    $best = $found | Sort-Object Version | Select-Object -First 1
    Say "[find-java] FOUND: $($best.Path) (Java $($best.Version))"
    # The ONLY stdout line:
    Write-Output $best.Path
    exit 0
}

Say "[find-java] no JDK 17+ found"
exit 1