@echo off
rem ============================================================
rem  common\doctor.bat
rem  Friendly `flutter doctor`: optional checks (Chrome /
rem  Visual Studio / desktop toolchains) are shown as [!]
rem  instead of a red [X].
rem
rem  USAGE:
rem      common\doctor.bat
rem ============================================================

setlocal
call "%~dp0env.bat"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0show-doctor.ps1"
endlocal
