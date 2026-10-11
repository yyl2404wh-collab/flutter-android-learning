@echo off
rem ============================================================
rem  common\clean-example.bat
rem  Remove generated build/platform files so an example (or all
rem  examples) is restored to its committed "initial" state.
rem
rem  KEPT  : lib/  test/  assets/  pubspec.yaml  analysis_options.yaml
rem           .gitignore  README.md  run-emulator.bat  run-chrome.bat
rem  REMOVED: android/  ios/  web/  windows/  linux/  macos/
rem            build/  .dart_tool/  .idea/   *.iml
rem            .metadata  .flutter-plugins  .flutter-plugins-dependencies
rem            .packages  pubspec.lock
rem
rem  USAGE :
rem      common\clean-example.bat             -> clean ALL examples
rem      common\clean-example.bat example2    -> clean one example
rem      common\clean-example.bat --list      -> show what would be removed
rem      common\clean-example.bat example2 --list
rem ============================================================

setlocal EnableExtensions EnableDelayedExpansion

set "_LIST=0"
set "_TARGET=%~1"

if /i "%_TARGET%"=="--list" ( set "_LIST=1" & set "_TARGET=" )
if /i "%_TARGET%"=="-l"     ( set "_LIST=1" & set "_TARGET=" )

rem A trailing --list / -l on the command line also enables list mode.
if /i "%~2"=="--list" ( set "_LIST=1" )
if /i "%~2"=="-l"     ( set "_LIST=1" )

set "_ROOT=%~dp0.."

if "%_TARGET%"=="" (
    pushd "%_ROOT%"
    for /d %%D in ("example*") do call :clean_one "%%~fD"
    popd
) else (
    set "_ABS=%_ROOT%\%_TARGET%"
    if not exist "!_ABS!\." (
        echo [clean] ERROR: directory not found: !_ABS!
        exit /b 1
    )
    call :clean_one "!_ABS!"
)

echo.
echo [clean] Done.
exit /b 0


:clean_one
set "_DIR=%~1"
echo.
echo [clean] === %_DIR%

rem --- Generated directories ---
rem Gradle produces path names longer than 260 chars; cmd's rmdir /S /Q
rem and plain PowerShell both fail on those. robocopy /MIR mirrors an
rem empty folder over the target (deleting everything, long-path safe),
rem then a plain rmdir removes the now-empty root.
for %%S in (android ios web windows linux macos build .dart_tool .idea) do (
    if exist "%_DIR%\%%S\" (
        if "!_LIST!"=="1" (
            echo [list] would remove dir  : %_DIR%\%%S
        ) else (
            echo [clean] removing dir  : %_DIR%\%%S
            set "_EMPTY=%TEMP%\clean_empty_%%~nS"
            mkdir "!_EMPTY!" >nul 2>&1
            robocopy "!_EMPTY!" "%_DIR%\%%S" /MIR /R:0 /W:0 /NFL /NDL /NJH /NJS >nul
            rmdir /S /Q "%_DIR%\%%S" >nul 2>&1
            rmdir /S /Q "!_EMPTY!" >nul 2>&1
        )
    )
)

rem --- Generated single files ---
for %%S in (.metadata .flutter-plugins .flutter-plugins-dependencies .packages pubspec.lock) do (
    if exist "%_DIR%\%%S" (
        if "!_LIST!"=="1" (
            echo [list] would remove file : %_DIR%\%%S
        ) else (
            echo [clean] removing file : %_DIR%\%%S
            del /F /Q "%_DIR%\%%S"
        )
    )
)

rem --- *.iml project files ---
if exist "%_DIR%\*.iml" (
    if "!_LIST!"=="1" (
        for %%S in ("%_DIR%\*.iml") do echo [list] would remove file : %%S
    ) else (
        for %%S in ("%_DIR%\*.iml") do (
            echo [clean] removing file : %%S
            del /F /Q "%%S"
        )
    )
)

exit /b 0
