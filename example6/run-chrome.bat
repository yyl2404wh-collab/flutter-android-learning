@echo off
rem ============================================================
rem  example6\run-chrome.bat
rem  Run the current Flutter project in the Chrome browser.
rem
rem  NOTE: this example uses WebView + WebGL, which do NOT work
rem        in a browser. Running on Chrome shows a friendly
rem        "please use the emulator" page instead.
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
