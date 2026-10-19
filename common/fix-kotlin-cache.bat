@echo off
rem ============================================================
rem  common\fix-kotlin-cache.bat
rem  Add the Kotlin incremental-cache workaround to a project's
rem  android\gradle.properties.
rem
rem  WHY:
rem    When the Pub cache (usually on C:) and the Flutter project
rem    (for example on D:) are on different drives, Kotlin's
rem    incremental compiler can fail with:
rem        Could not close incremental caches ...
rem        this and base files have different roots ...
rem    Disabling incremental compilation avoids the problem.
rem
rem  USAGE:
rem      common\fix-kotlin-cache.bat [project-dir]
rem
rem  Generated android\ files are normally not edited by hand, but
rem  this one is the documented exception (see AGENTS.md).
rem ============================================================

setlocal

set "_PROJ=%~1"
if "%_PROJ%"=="" set "_PROJ=."

set "_GP=%_PROJ%\android\gradle.properties"
if not exist "%_GP%" exit /b 0

rem Already patched?
findstr /C:"kotlin.incremental=false" "%_GP%" >nul 2>&1
if not errorlevel 1 exit /b 0

>>"%_GP%" echo.
>>"%_GP%" echo # Workaround: avoid Kotlin incremental cache failures when
>>"%_GP%" echo # the Pub cache and the project are on different drives.
>>"%_GP%" echo kotlin.compiler.execution.strategy=in-process
>>"%_GP%" echo kotlin.incremental=false

echo [kotlin-cache] Added workaround to %_GP%
exit /b 0
