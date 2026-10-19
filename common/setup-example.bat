@echo off
rem ============================================================
rem  common\setup-example.bat
rem  Run flutter create to generate android/ web/ platform dirs,
rem  then restore pre-prepared course-specific files.
rem
rem  USAGE:
rem      common\setup-example.bat                  (current dir)
rem      common\setup-example.bat example2         (target subdir)
rem      common\setup-example.bat "D:\path\app"    (absolute path)
rem ============================================================

setlocal
call "%~dp0env.bat"

set "_PROJ=%~1"
if "%_PROJ%"=="" set "_PROJ=."

rem Resolve to absolute path and project name
for %%I in ("%_PROJ%") do set "_ABS=%%~fI"
for %%I in ("%_ABS%") do set "_NAME=%%~nxI"

if "%_NAME%"=="" (
    echo [setup-example][ERROR] Cannot resolve project name: %_PROJ%
    exit /b 1
)

echo [setup-example] Project dir: %_ABS%
echo [setup-example] Project name: %_NAME%

pushd "%_ABS%" >nul
if errorlevel 1 (
    echo [setup-example][ERROR] Directory not found: %_ABS%
    exit /b 1
)

rem Already initialized? Skip flutter create but still run pub get.
rem NOTE: newer Flutter templates generate build.gradle.kts, so check
rem       the android\app directory instead of a specific gradle file.
if exist "android\app" if exist "web\index.html" goto :pub_get

rem Back up course-specific files (flutter create will overwrite them)
set "_BAK=%TEMP%\flutter_vibe_setup_%RANDOM%"
mkdir "%_BAK%" 2>nul
if exist "analysis_options.yaml" copy /Y "analysis_options.yaml" "%_BAK%\" >nul
if exist "README.md"             copy /Y "README.md"             "%_BAK%\" >nul
if exist ".gitignore"            copy /Y ".gitignore"            "%_BAK%\" >nul

echo [setup-example] Running flutter create (generates android/, web/) ...
call flutter create --org com.example --project-name "%_NAME%" --platforms=android,web .
if errorlevel 1 (
    echo [setup-example][ERROR] flutter create failed. See output above.
    echo                        Common cause: Flutter not installed, or env.bat paths wrong.
    rmdir /S /Q "%_BAK%" >nul 2>&1
    popd
    exit /b 1
)

:pub_get
rem Restore the files we backed up (if any)
if exist "%_BAK%\analysis_options.yaml" copy /Y "%_BAK%\analysis_options.yaml" "analysis_options.yaml" >nul
if exist "%_BAK%\README.md"             copy /Y "%_BAK%\README.md"             "README.md" >nul
if exist "%_BAK%\.gitignore"            copy /Y "%_BAK%\.gitignore"            ".gitignore" >nul
rmdir /S /Q "%_BAK%" >nul 2>&1

rem Windows + WebView plugins: avoid the Kotlin incremental cache error
rem seen when the Pub cache and the project are on different drives.
call "%~dp0fix-kotlin-cache.bat" "%CD%"

echo [setup-example] Running flutter pub get ...
call flutter pub get
set "_ERR=%ERRORLEVEL%"

popd
if %_ERR% NEQ 0 (
    echo [setup-example][ERROR] flutter pub get failed.
    exit /b %_ERR%
)
echo [setup-example] Done.
exit /b 0