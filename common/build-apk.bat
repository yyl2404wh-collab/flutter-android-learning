@echo off
rem ============================================================
rem  common\build-apk.bat
rem  Build an Android APK (output: build\app\outputs\flutter-apk\)
rem
rem  USAGE:
rem      common\build-apk.bat                       (current dir, default --debug)
rem      common\build-apk.bat example1              (target subdir)
rem      common\build-apk.bat example1 --release    (release build)
rem ============================================================

setlocal
call "%~dp0env.bat"

set "_PROJ=%~1"
if "%_PROJ%"=="" set "_PROJ=."
shift

set "_MODE=--debug"
set "_EXTRA="
:parse_args
if "%~1"=="" goto :parse_done
if /I "%~1"=="--debug"   set "_MODE=--debug"
if /I "%~1"=="--release" set "_MODE=--release"
if /I "%~1"=="--profile" set "_MODE=--profile"
if not "%~1"=="--debug" if not "%~1"=="--release" if not "%~1"=="--profile" set "_EXTRA=%_EXTRA% %~1"
shift
goto :parse_args
:parse_done

for %%I in ("%_PROJ%") do set "_ABS=%%~fI"

if not exist "%_ABS%\pubspec.yaml" (
    echo [build-apk][ERROR] %_ABS% is not a Flutter project (missing pubspec.yaml).
    echo             Run first: common\setup-example.bat %_PROJ%
    exit /b 1
)

pushd "%_ABS%" >nul
if errorlevel 1 (
    echo [build-apk][ERROR] Directory not found: %_ABS%
    exit /b 1
)

rem Windows + WebView plugins: avoid the Kotlin incremental cache error.
call "%~dp0fix-kotlin-cache.bat" "%CD%"

echo [build-apk] flutter pub get ...
call flutter pub get
if errorlevel 1 (
    popd
    exit /b 1
)

echo [build-apk] flutter build apk %_MODE%%_EXTRA%
call flutter build apk %_MODE%%_EXTRA%
set "_ERR=%ERRORLEVEL%"

if %_ERR% EQU 0 (
    echo.
    echo [build-apk] Build succeeded:
    echo             %CD%\build\app\outputs\flutter-apk\
    dir /B "build\app\outputs\flutter-apk\*.apk" 2>nul
)

popd
exit /b %_ERR%