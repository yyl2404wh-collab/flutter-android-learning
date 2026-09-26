@echo off
rem ============================================================
rem  common\list-devices.bat
rem  Show AVD list, adb device list, and flutter devices.
rem ============================================================

setlocal
call "%~dp0env.bat"

echo === AVD list ===
emulator -list-avds
echo.

echo === adb devices ===
adb devices
echo.

echo === flutter devices ===
call flutter devices
echo.

echo === Hints ===
echo   - If no emulator shows up, run common\start-emulator.bat first.
echo   - If a physical device does not show up, check USB debugging
echo     and driver installation.

endlocal