@echo off
:: ============================================================
::  AAKAR - Fast Windows Launcher
::  Skips pub get if pubspec.yaml hasn't changed.
::  NEVER runs flutter clean. Uses persistent build cache.
:: ============================================================

:: --- Environment Setup ---
set JAVA_HOME=C:\Program Files\Android\Android Studio\jbr
set PATH=C:\Users\Admin\flutter\bin;C:\Users\Admin\tools;%JAVA_HOME%\bin;%LOCALAPPDATA%\Android\Sdk\platform-tools;%PATH%
set PUB_CACHE=%LOCALAPPDATA%\Pub\Cache

:: --- Smart dependency check ---
:: Only run pub get if pubspec.yaml is newer than pubspec.lock
set PUBSPEC=pubspec.yaml
set LOCKFILE=pubspec.lock
set NEEDGET=0

if not exist "%LOCKFILE%" (
    echo [INFO] pubspec.lock not found. Running flutter pub get...
    set NEEDGET=1
) else (
    :: Compare modification timestamps using PowerShell
    for /f %%A in ('powershell -NoProfile -Command "(Get-Item \"%PUBSPEC%\").LastWriteTime -gt (Get-Item \"%LOCKFILE%\").LastWriteTime"') do set NEWER=%%A
    if /i "%NEWER%"=="True" (
        echo [INFO] pubspec.yaml changed. Running flutter pub get...
        set NEEDGET=1
    ) else (
        echo [INFO] pubspec.yaml unchanged. Skipping flutter pub get.
    )
)

if "%NEEDGET%"=="1" (
    flutter pub get
    if errorlevel 1 (
        echo [ERROR] flutter pub get failed. Aborting.
        pause
        exit /b 1
    )
)

:: --- Launch App ---
echo.
echo [INFO] Launching AAKAR on Windows (incremental build)...
flutter run -d windows
