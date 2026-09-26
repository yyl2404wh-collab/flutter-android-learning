@echo off
rem ============================================================
rem  example2\run-chrome.bat
rem  Run the current Flutter project in the Chrome browser.
rem
rem  REQUIRES: common\bootstrap.bat has been run (Flutter Web enabled).
rem ============================================================

setlocal
call "%~dp0..\common\env.bat"

pushd "%~dp0"
echo.
echo [run-chrome] Running flutter run -d chrome ...
echo              First run downloads the Chrome engine (~2~5 minutes).
call flutter run -d chrome
set "_ERR=%ERRORLEVEL%"
popd
endlocal & exit /b %_ERR%
