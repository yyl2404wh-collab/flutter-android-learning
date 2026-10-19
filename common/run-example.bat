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

rem Collect the remaining arguments for flutter run.
rem NOTE: %* is NOT affected by shift, so it still contains the
rem       project directory. Rebuild the argument list manually.
set "_ARGS="
:collect_args
if "%~1"=="" goto :args_done
set "_ARGS=%_ARGS% "%~1""
shift
goto :collect_args
:args_done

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

rem Windows + WebView plugins: avoid the Kotlin incremental cache error.
call "%~dp0fix-kotlin-cache.bat" "%CD%"

echo [run-example] flutter pub get ...
call flutter pub get
if errorlevel 1 (
    popd
    exit /b 1
)

echo [run-example] flutter run%_ARGS%
call flutter run%_ARGS%
set "_ERR=%ERRORLEVEL%"
popd
exit /b %_ERR%