@echo off
rem ============================================================
rem  common\env.bat  --  Load Flutter / Android / Java into PATH
rem
rem  USAGE (must call in the same cmd window):
rem      call common\env.bat
rem      flutter --version
rem      adb devices
rem      javac -version
rem
rem  EXPECTED INSTALL PATHS (edit the three set lines below if
rem  you installed them elsewhere):
rem      Flutter SDK : D:\Android\FlutterSDK
rem      Android SDK : D:\Android\Sdk
rem      JDK 17+     : auto-detected, or D:\Android\jdk-17
rem
rem  This script always exits with 0.  Calling it multiple times
rem  adds duplicate entries to PATH; cmd handles duplicates fine.
rem ============================================================

set "_FLUTTER_HOME=D:\Android\FlutterSDK"
set "_ANDROID_HOME=D:\Android\Sdk"

set "FLUTTER_HOME=%_FLUTTER_HOME%"
set "ANDROID_HOME=%_ANDROID_HOME%"
set "ANDROID_SDK_ROOT=%_ANDROID_HOME%"

rem China network mirrors (keep reachable when googleapis.com is blocked).
rem Flutter engine artifacts only live on storage.googleapis.com, so point the
rem engine download base at the official China mirror. PUB_HOSTED_URL mirrors
rem pub.dev for `flutter pub get`.
set "FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn"
set "PUB_HOSTED_URL=https://pub.flutter-io.cn"

rem Try to find an installed JDK 17+ on the system (silent, no download).
rem stdout of find-java.ps1 carries ONLY the JAVA_HOME path (nothing else).
set "_JAVA_HOME="
for /f "usebackq delims=" %%J in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0find-java.ps1" -Quiet 2^>nul`) do (
    if exist "%%J\bin\java.exe" set "_JAVA_HOME=%%J"
)
if defined _JAVA_HOME (
    set "JAVA_HOME=%_JAVA_HOME%"
)

rem Prepend tool folders to PATH (idempotent, duplicates are harmless)
set "PATH=%_FLUTTER_HOME%\bin;%_ANDROID_HOME%\platform-tools;%_ANDROID_HOME%\emulator;%_ANDROID_HOME%\cmdline-tools\latest\bin;%PATH%"
if defined _JAVA_HOME set "PATH=%_JAVA_HOME%\bin;%PATH%"

rem Tool existence checks (warnings only, do not affect exit code)
if not exist "%_FLUTTER_HOME%\bin\flutter.bat" (
    echo [env][warn] Flutter SDK not found at: %_FLUTTER_HOME%\bin\flutter.bat
)
if not exist "%_ANDROID_HOME%\platform-tools\adb.exe" (
    echo [env][warn] adb.exe not found at: %_ANDROID_HOME%\platform-tools\adb.exe
)
if not exist "%_ANDROID_HOME%\emulator\emulator.exe" (
    echo [env][warn] emulator.exe not found at: %_ANDROID_HOME%\emulator\emulator.exe
)
if not exist "%_ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" (
    echo [env][hint] cmdline-tools not ready at: %_ANDROID_HOME%\cmdline-tools\latest\bin\
    echo            Run common\bootstrap.bat to auto-fix the layout.
)
if not defined _JAVA_HOME (
    echo [env][hint] JDK 17+ not detected. Run common\bootstrap.bat to auto-install.
)

echo.
echo [env] FLUTTER_HOME=%FLUTTER_HOME%
echo [env] ANDROID_HOME =%ANDROID_HOME%
echo [env] JAVA_HOME    =%_JAVA_HOME%
echo [env] You can now run: flutter / adb / emulator / sdkmanager / java
echo.

exit /b 0