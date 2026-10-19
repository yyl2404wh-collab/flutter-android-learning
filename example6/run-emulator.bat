@echo off
rem ============================================================
rem  example6\run-emulator.bat
rem  Run the current Flutter project on an Android emulator.
rem
rem  STEPS:
rem    1) Load PATH (call common\env.bat)
rem    2) Auto-launch emulator (no-op if already running)
rem    3) flutter run
rem
rem  NOTE: this example uses WebView + WebGL, which only work on
rem        Android (not in the Chrome browser).
rem ============================================================

setlocal
call "%~dp0..\common\env.bat"

pushd "%~dp0"
rem Windows + WebView plugins: avoid the Kotlin incremental cache error.
call "%~dp0..\common\fix-kotlin-cache.bat" "%CD%"
echo.
echo [run-emulator] Current device list:
call flutter devices
echo.

rem Launch emulator (no-op if already running)
call "%~dp0..\common\start-emulator.bat"

echo.
echo [run-emulator] Running flutter run ...
echo                 First time is slow (Gradle download, first compile).
call flutter run
set "_ERR=%ERRORLEVEL%"
popd
endlocal & exit /b %_ERR%
