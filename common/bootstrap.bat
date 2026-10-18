@echo off
rem ============================================================
rem  common\bootstrap.bat  --  one-shot dev environment setup
rem
rem  PREREQUISITES (only 4 files to download by hand):
rem      1) Flutter SDK            -> D:\Android\FlutterSDK
rem      2) Android SDK folder     -> D:\Android\Sdk
rem      3) Commandline Tools      -> D:\Android\Sdk\cmdline-tools\
rem      4) JDK 17+                -> auto-installed by this script
rem
rem  This script auto-completes the rest:
rem    [0]   Configure Gradle Aliyun mirror (global ~/.gradle/init.gradle)
rem    [1/7] Install JDK 17+ (auto-detect, or download Temurin)
rem    [2/7] Fix cmdline-tools layout (require latest/bin/sdkmanager.bat)
rem    [3/7] Accept Android SDK licenses (pre-write hash files)
rem    [4/7] Install platforms;android-34 / build-tools;34.0.0 / system-image
rem    [5/7] Create emulator flutter_avd
rem    [6/7] Enable Flutter Web
rem    [7/7] Run flutter doctor for verification
rem
rem  USAGE: double-click common\bootstrap.bat, or run it from cmd.
rem ============================================================

call "%~dp0env.bat"

echo.
echo ==========================================================
echo   Flutter / Android dev environment setup
echo ==========================================================
echo.

rem ------------------------------------------------------------
rem  Configure Gradle Aliyun mirror (default for this machine)
rem    Copy common\gradle\init.gradle to the user Gradle home so that
rem    `flutter build` / `flutter run` resolve Maven / Google deps from
rem    Aliyun first. This is a global setting (applies to every Gradle
rem    build) and is NOT overwritten by `flutter create`.
rem ------------------------------------------------------------
echo Configuring Gradle Aliyun mirror ...
set "_ERR="
set "_GRADLE_HOME=%USERPROFILE%\.gradle"
rem If %USERPROFILE% failed to expand, _GRADLE_HOME still contains '%'.
rem In that case skip, otherwise we would create a literal "%_GRADLE_HOME%" dir.
echo %_GRADLE_HOME% | findstr "%%" >nul
if not errorlevel 1 (
    echo [WARN] Could not resolve USERPROFILE; Aliyun Gradle mirror not installed.
    set "_ERR=1"
) else (
    if not exist "%_GRADLE_HOME%" mkdir "%_GRADLE_HOME%"
    copy /Y "%~dp0gradle\init.gradle" "%_GRADLE_HOME%\init.gradle" >nul
    if exist "%_GRADLE_HOME%\init.gradle" (
        echo       Wrote %_GRADLE_HOME%\init.gradle
    ) else (
        echo [WARN] Could not write Gradle init script. Aliyun mirror will not apply.
        set "_ERR=1"
    )
)
echo.

set "_CMDLINE=%ANDROID_HOME%\cmdline-tools"

rem ------------------------------------------------------------
rem  Step 1: ensure JDK 17+ (auto-detect, or download Temurin 17)
rem ------------------------------------------------------------
echo [1/7] Ensuring JDK 17+ ...
set "_JAVA_HOME="
rem stdout of install-jdk.ps1 carries ONLY the JAVA_HOME path;
rem progress messages go to stderr and are shown directly in console.
for /f "usebackq delims=" %%J in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-jdk.ps1"`) do (
    echo       [bootstrap] captured from script: %%J
    if exist "%%J\bin\java.exe" set "_JAVA_HOME=%%J"
)
if not defined _JAVA_HOME (
    echo [ERROR] Could not install or find JDK 17+. See messages above.
    set "_ERR=1"
    goto :finish
)
echo       Found / installed at: %_JAVA_HOME%
set "JAVA_HOME=%_JAVA_HOME%"
set "PATH=%_JAVA_HOME%\bin;%PATH%"
echo.

rem ------------------------------------------------------------
rem  Step 2: fix cmdline-tools layout
rem    Expected: %ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat
rem ------------------------------------------------------------
echo [2/7] Checking cmdline-tools layout ...
if exist "%_CMDLINE%\latest\bin\sdkmanager.bat" (
    echo       Already in \latest\bin\ layout. Skipping.
) else if exist "%_CMDLINE%\bin\sdkmanager.bat" (
    echo       Found sdkmanager.bat under %_CMDLINE%\bin\,
    echo       sdkmanager requires \latest\bin\. Auto-fixing ...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix-cmdline-tools.ps1" -SdkRoot "%ANDROID_HOME%"
    if not exist "%_CMDLINE%\latest\bin\sdkmanager.bat" (
        echo [ERROR] sdkmanager.bat still missing. Please check: %_CMDLINE%
        set "_ERR=1"
        goto :finish
    )
) else (
    echo [ERROR] sdkmanager.bat not found. Please ensure cmdline-tools is at:
    echo        %_CMDLINE%
    set "_ERR=1"
    goto :finish
)
echo.

rem ------------------------------------------------------------
rem  Step 3: accept Android SDK licenses
rem    Pre-write license files to skip "y/N" interaction.
rem    Always write all three lines (in case previous run left partial).
rem ------------------------------------------------------------
echo [3/7] Configuring Android SDK licenses ...
mkdir "%ANDROID_HOME%\licenses" 2>nul
(echo 8933bad161af4178b1185d1a37fbf41ea5269c55& echo d56f5187479451eabf01fb78af6dfcb131a6481e& echo 24333f8a63b6825ea9c5514f83c2829b004d1fee)>"%ANDROID_HOME%\licenses\android-sdk-license"
echo       android-sdk-license (3 hashes)
echo 84831b9409646a918e30573bab4c9c91346d8abd>"%ANDROID_HOME%\licenses\android-sdk-preview-license"
echo       android-sdk-preview-license
echo d975f751698a77b662f1254ddbeed3901e976f5a>"%ANDROID_HOME%\licenses\intel-android-extra-license"
echo       intel-android-extra-license
echo       License files written.
echo.

rem ------------------------------------------------------------
rem  Step 4: install required SDK components
rem    Flutter 3.x defaults: compileSdk=34 / targetSdk=34
rem    NOTE: must use `call` - invoking a .bat without `call` never
rem          returns control to this script.
rem ------------------------------------------------------------
echo [4/7] Installing Android platform and build tools ...
echo       (First-time install: 3~10 minutes, please wait)
call "%_CMDLINE%\latest\bin\sdkmanager.bat" "platforms;android-34" "build-tools;34.0.0" "system-images;android-34;google_apis;x86_64"
if errorlevel 1 (
    echo [WARN] Component install failed. See log above. Manual retry:
    echo        call "%_CMDLINE%\latest\bin\sdkmanager.bat" "platforms;android-34" "build-tools;34.0.0" "system-images;android-34;google_apis;x86_64"
    set "_ERR=1"
)
echo.

rem ------------------------------------------------------------
rem  Step 5: create AVD emulator
rem    NOTE: some newer system images do not ship devices.xml and
rem          avdmanager prints a scary "Could not load devices.xml"
rem          error - it is harmless. We verify the real outcome via
rem          `emulator -list-avds` (no Java needed, clean output).
rem ------------------------------------------------------------
echo [5/7] Creating emulator flutter_avd ...
set "_AVD_EXISTS=0"
for /f "delims=" %%A in ('"%ANDROID_HOME%\emulator\emulator.exe" -list-avds 2^>nul') do (
    if /I "%%A"=="flutter_avd" set "_AVD_EXISTS=1"
)
if "%_AVD_EXISTS%"=="1" (
    echo       flutter_avd already exists. Skipping.
) else (
    echo       Note: a "Could not load devices.xml" message from avdmanager
    echo       is harmless for this system image - the AVD is still created.
    echo no|call "%_CMDLINE%\latest\bin\avdmanager.bat" create avd -n flutter_avd -k "system-images;android-34;google_apis;x86_64" -d pixel_5 --force >nul 2>&1
    set "_AVD_EXISTS=0"
    for /f "delims=" %%A in ('"%ANDROID_HOME%\emulator\emulator.exe" -list-avds 2^>nul') do (
        if /I "%%A"=="flutter_avd" set "_AVD_EXISTS=1"
    )
    if "%_AVD_EXISTS%"=="1" (
        echo       flutter_avd created.
    ) else (
        echo [WARN] AVD creation failed. Manual retry:
        echo        call "%_CMDLINE%\latest\bin\avdmanager.bat" create avd -n flutter_avd -k "system-images;android-34;google_apis;x86_64" -d pixel_5
        set "_ERR=1"
    )
)
echo.

rem ------------------------------------------------------------
rem  Step 6: enable Flutter Web (for Chrome run)
rem ------------------------------------------------------------
echo [6/7] Enabling Flutter Web ...
call flutter config --enable-web
echo.

rem ------------------------------------------------------------
rem  Step 7: accept Flutter-visible Android licenses, then verify
rem    flutter doctor --android-licenses validates more hashes
rem    than the pre-written license files cover.
rem    NOTE: this block deliberately avoids parenthesized echo
rem          content like "1)" - an unescaped ) inside a ( ... )
rem          block terminates the block and raises cmd parse
rem          errors such as "Init was unexpected at this time."
rem ------------------------------------------------------------
echo [7/7] Accepting Android licenses + flutter doctor verification ...
echo.
(for /l %%i in (1,1,20) do @echo y)>"%TEMP%\flutter_vibe_yes.txt"
call flutter doctor --android-licenses <"%TEMP%\flutter_vibe_yes.txt" >nul 2>&1
del "%TEMP%\flutter_vibe_yes.txt" >nul 2>&1
call flutter doctor

echo.
echo ==========================================================
if not defined _ERR goto :success
echo   Some steps reported issues. Please retry manually
echo   per the hints above. This script is idempotent.
echo ==========================================================
exit /b 1

:success
echo   Setup succeeded!
echo.
echo   Next steps:
echo     1. Init first example:  common\setup-example.bat example1
echo     2. Run on emulator:     common\start-emulator.bat  then  example1\run-emulator.bat
echo     3. Run on Chrome:       example1\run-chrome.bat
echo ==========================================================
exit /b 0

:finish
echo.
echo ==========================================================
echo   Setup aborted.
echo ==========================================================
exit /b 1