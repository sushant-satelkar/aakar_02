# ============================================================
#  AAKAR - PowerShell Fast Launch Script
#  Usage: .\dev_run.ps1
#  - Uses persistent PUB_CACHE
#  - Only runs pub get when pubspec.yaml changes
#  - Never runs flutter clean
#  - Preserves build/ and .dart_tool/ for incremental builds
# ============================================================

$ErrorActionPreference = "Stop"

# Paths
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Pubspec = Join-Path $ProjectDir "pubspec.yaml"
$Lockfile = Join-Path $ProjectDir "pubspec.lock"
$FlutterBin = "C:\Users\Admin\flutter\bin\flutter.bat"

# Ensure PUB_CACHE is set for this session
$env:PUB_CACHE = "$env:LOCALAPPDATA\Pub\Cache"
Write-Host "[INFO] PUB_CACHE = $env:PUB_CACHE" -ForegroundColor Cyan

# ── Smart pub get ─────────────────────────────────────────────
$needGet = $false

if (-not (Test-Path $Lockfile)) {
    Write-Host "[INFO] pubspec.lock missing → running flutter pub get..." -ForegroundColor Yellow
    $needGet = $true
}
else {
    $pubspecTime = (Get-Item $Pubspec).LastWriteTime
    $lockTime = (Get-Item $Lockfile).LastWriteTime
    if ($pubspecTime -gt $lockTime) {
        Write-Host "[INFO] pubspec.yaml changed ($pubspecTime > $lockTime) → running flutter pub get..." -ForegroundColor Yellow
        $needGet = $true
    }
    else {
        Write-Host "[INFO] pubspec.yaml unchanged → skipping flutter pub get ✓" -ForegroundColor Green
    }
}

if ($needGet) {
    & $FlutterBin pub get
    if ($LASTEXITCODE -ne 0) {
        Write-Error "[ERROR] flutter pub get failed."
        exit 1
    }
}

# ── Build status ──────────────────────────────────────────────
$buildDir = Join-Path $ProjectDir "build\windows"
if (Test-Path $buildDir) {
    Write-Host "[INFO] Existing build found → incremental build will be used ✓" -ForegroundColor Green
}
else {
    Write-Host "[INFO] No prior build found → full build will run (first time only)" -ForegroundColor Yellow
}

# ── Launch ────────────────────────────────────────────────────
Write-Host ""
Write-Host "[LAUNCH] flutter run -d windows" -ForegroundColor Magenta
Set-Location $ProjectDir
& $FlutterBin run -d windows
