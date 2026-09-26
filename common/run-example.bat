@echo off
rem ============================================================
rem  common\run-example.bat
rem  Run flutter run on a given Flutter project.
rem
rem  USAGE:
rem      common\run-example.bat                (current dir)
rem      common\run-example.bat example1       (target subdir)
rem      common\run-example.bat "D:\path\app"  (absolute path)
rem
rem  Extra args are forwarded to flutter run, e.g.:
rem      common\run-example.bat example1 -d emulator-5554 --release
rem ============================================================

setlocal
call "%~dp0env.bat"

set "_PROJ=%~1"
if "%_PROJ%"=="" set "_PROJ=."
shift

for %%I in ("%_PROJ%") do set "_ABS=%%~fI"

if not exist "%_ABS%\pubspec.yaml" (
    echo [run-example][ERROR] %_ABS% is not a Flutter project (missing pubspec.yaml).
    echo              Run first: common\setup-example.bat %_PROJ%
    exit /b 1
)

pushd "%_ABS%" >nul
if errorlevel 1 (
    echo [run-example][ERROR] Directory not found: %_ABS%
    exit /b 1
)

echo [run-example] flutter pub get ...
call flutter pub get
if errorlevel 1 (
    popd
    exit /b 1
)

echo [run-example] flutter run %*
call flutter run %*
set "_ERR=%ERRORLEVEL%"
popd
exit /b %_ERR%