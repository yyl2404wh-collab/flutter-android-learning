@echo off
rem ============================================================
rem  common\start-emulator.bat
rem  Launch an Android emulator AVD.
rem
rem  USAGE:
rem      common\start-emulator.bat                  (auto-pick first AVD)
rem      common\start-emulator.bat my_avd           (start a named AVD)
rem      common\start-emulator.bat --list / -l      (list AVDs only)
rem ============================================================

setlocal
call "%~dp0env.bat"

set "_ACTION=run"
set "_AVD="

if /I "%~1"=="--list" set "_ACTION=list"
if /I "%~1"=="-l"     set "_ACTION=list"

if "%_ACTION%"=="list" (
    echo [emulator] Available AVDs:
    emulator -list-avds
    if errorlevel 1 (
        echo [emulator][ERROR] emulator command not found or failed.
    )
    exit /b %ERRORLEVEL%
)

if not "%~1"=="" if not "%~1"=="--list" if not "%~1"=="-l" set "_AVD=%~1"

if "%_AVD%"=="" (
    for /f "delims=" %%A in ('emulator -list-avds 2^>nul') do (
        if not defined _AVD set "_AVD=%%A"
    )
)

if "%_AVD%"=="" (
    echo [emulator][ERROR] No AVD available. Create one with:
    echo     avdmanager create avd -n my_avd -k "system-images;android-34;google_apis;x86_64" -d pixel
    echo     See INSTALL.md section 4.
    exit /b 1
)

rem No-op when an emulator is already running.
adb devices 2>nul | findstr /R /C:"^emulator-[0-9]" | findstr /C:"device" >nul
if not errorlevel 1 (
    echo [emulator] An emulator is already running. Skipping launch.
    adb devices
    exit /b 0
)

echo [emulator] Starting AVD: %_AVD%
echo [emulator] Hint: first boot is slow (5~15 minutes). Wait for the emulator
echo            to fully boot before flutter run can detect it.
echo [emulator] This call does not block. To kill later: adb -s emulator-5554 emu kill
start "" emulator -avd "%_AVD%" -no-snapshot-load -no-boot-anim
exit /b 0