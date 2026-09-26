# common\fix-cmdline-tools.ps1
# Relocate cmdline-tools\bin to cmdline-tools\latest\bin (the layout
# sdkmanager requires).
# Usage (called automatically by bootstrap.bat):
#     powershell -NoProfile -ExecutionPolicy Bypass -File fix-cmdline-tools.ps1 -SdkRoot D:\Android\Sdk
# Output: diagnostics to stderr; nothing on stdout (bootstrap.bat
#         does not capture this script's stdout).

param([string]$SdkRoot = "D:\Android\Sdk")

$ErrorActionPreference = "Stop"

function Say {
    param([string]$msg)
    [Console]::Error.WriteLine($msg)
}

$src = Join-Path $SdkRoot "cmdline-tools"
$dst = Join-Path $src "latest"

if (-not (Test-Path -LiteralPath $src)) {
    Say "[fix-cmdline-tools][ERROR] not found: $src"
    exit 2
}

# 1) Make sure the latest/ dir exists
if (-not (Test-Path -LiteralPath $dst)) {
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
}

# 2) Move everything under src (except latest) into dst
$items = Get-ChildItem -LiteralPath $src -Force | Where-Object { $_.Name -ne "latest" }
if ($items.Count -eq 0) {
    Say "[fix-cmdline-tools] nothing to move under $src, skipping."
    exit 0
}

foreach ($item in $items) {
    try {
        Move-Item -LiteralPath $item.FullName -Destination $dst -Force
        Say "[fix-cmdline-tools] moved: $($item.Name)"
    } catch {
        Say "[fix-cmdline-tools][WARN] move failed: $($item.Name) -- $($_.Exception.Message)"
    }
}

# 3) Verify
$expected = Join-Path $dst "bin\sdkmanager.bat"
if (Test-Path -LiteralPath $expected) {
    Say "[fix-cmdline-tools] OK: sdkmanager.bat is now at $dst\bin\"
    exit 0
} else {
    Say "[fix-cmdline-tools][ERROR] still missing after move: $expected"
    exit 1
}