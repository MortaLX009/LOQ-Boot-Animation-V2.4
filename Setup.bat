
@echo off
setlocal EnableExtensions
title LOQ Boot Animation Setup
color 0B

set "KEY=HKCU\Software\Microsoft\Windows NT\CurrentVersion\Winlogon"
set "DEST=C:\BootVideo"
set "ARCHIVE=%~dp0LOQ Animation.zip"
set "EXTRACTOR=%~dp07za.exe"
set "TEMP_DIR=%TEMP%\LOQBootSetup_%RANDOM%%RANDOM%"
set "ZIP_PASSWORD=2678"
set "DESKTOP=%USERPROFILE%\Desktop"
set "SHORTCUT=%DESKTOP%\Configure LOQ.lnk"
set "CONFIG=%DEST%\Configure LOQ.bat"
set "SETUPFILE=%~f0"

echo.
echo ================================================
echo          LOQ BOOT ANIMATION SETUP
echo ================================================
echo.

REM Require administrator rights for C:\BootVideo
net session >nul 2>&1
if errorlevel 1 (
    echo Requesting administrator permission...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

if exist "%DEST%" (
    echo [ERROR] C:\BootVideo already exists.
    pause
    exit /b 1
)

REM Do not overwrite another Shell configuration
reg query "%KEY%" /v Shell >nul 2>&1
if not errorlevel 1 (
    echo [ERROR] A Shell value already exists.
    echo Setup will not overwrite it.
    pause
    exit /b 1
)

if not exist "%ARCHIVE%" (
    echo [ERROR] LOQ Animation.zip missing.
    pause
    exit /b 1
)

if not exist "%EXTRACTOR%" (
    echo [ERROR] 7za.exe missing.
    pause
    exit /b 1
)

echo [OK] Setup files found.
echo [OK] Registry conflict check passed.
echo.
choice /C YN /N /M "Install LOQ Boot Animation? [Y/N]: "
if errorlevel 2 exit /b

REM ================================================
REM EXTRACT
REM ================================================

echo.
echo Extracting archive...

mkdir "%TEMP_DIR%" >nul 2>&1
if errorlevel 1 goto :error

"%EXTRACTOR%" x "%ARCHIVE%" -y "-p%ZIP_PASSWORD%" "-o%TEMP_DIR%"
if errorlevel 1 goto :error

for %%F in (silentboot.vbs mpv.exe loq.mp4 sound.mp3) do (
    if not exist "%TEMP_DIR%\%%F" (
        echo [ERROR] Missing archive file: %%F
        goto :error
    )
)

REM ================================================
REM INSTALL
REM ================================================

echo.
echo Installing files...

mkdir "%DEST%" >nul 2>&1
if errorlevel 1 goto :error

for %%F in (silentboot.vbs mpv.exe loq.mp4 sound.mp3) do (
    copy /Y "%TEMP_DIR%\%%F" "%DEST%\%%F" >nul
    if errorlevel 1 goto :error
)

rmdir /s /q "%TEMP_DIR%" >nul 2>&1

REM ================================================
REM GENERATE CONFIGURER
REM ================================================

echo.
echo Generating Configurer...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$lines = [IO.File]::ReadAllLines($env:SETUPFILE); $marker = [Array]::IndexOf($lines, '::CONFIGURER_SOURCE_START::'); if ($marker -lt 0) { exit 1 }; $content = $lines[($marker + 1)..($lines.Length - 1)]; [IO.File]::WriteAllLines($env:CONFIG, $content, [Text.Encoding]::Default); if (!(Test-Path -LiteralPath $env:CONFIG)) { exit 1 }"

if errorlevel 1 goto :error
if not exist "%CONFIG%" goto :error

REM ================================================
REM CREATE DESKTOP SHORTCUT
REM This creates a shortcut only. It does NOT launch it.
REM ================================================

echo.
echo Creating desktop shortcut...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$w=New-Object -ComObject WScript.Shell; $l=$w.CreateShortcut($env:SHORTCUT); $l.TargetPath=$env:CONFIG; $l.WorkingDirectory=$env:DEST; $l.Description='LOQ Boot Animation Configurer'; $l.Save(); if (!(Test-Path -LiteralPath $env:SHORTCUT)) { exit 1 }"

if errorlevel 1 goto :error
if not exist "%SHORTCUT%" goto :error

REM ================================================
REM FINISHED
REM ================================================

echo.
echo ================================================
echo       INSTALLATION COMPLETED SUCCESSFULLY
echo ================================================
echo.
echo Installation: C:\BootVideo
echo Shortcut: Desktop
echo.
echo Configurer was NOT launched.
echo LOQ Animation is currently disabled.
echo.
pause
exit /b 0

:error
echo.
echo [ERROR] Setup failed.
echo Cleaning incomplete installation...

rmdir /s /q "%TEMP_DIR%" >nul 2>&1
del /f /q "%SHORTCUT%" >nul 2>&1
rmdir /s /q "%DEST%" >nul 2>&1

pause
exit /b 1


::CONFIGURER_SOURCE_START::
@echo off
setlocal EnableExtensions
title LOQ Boot Animation Configurer
color 0B

set "KEY=HKCU\Software\Microsoft\Windows NT\CurrentVersion\Winlogon"
set "DEST=C:\BootVideo"
set "CUSTOM=wscript.exe "C:\BootVideo\silentboot.vbs""
set "SHORTCUT=%USERPROFILE%\Desktop\Configure LOQ.lnk"

:menu
cls
echo.
echo ================================================
echo          LOQ BOOT ANIMATION CONFIGURER
echo ================================================
echo.

call :getstatus

if "%STATUS%"=="ENABLED" (
    echo 1. Disable LOQ Animation
) else if "%STATUS%"=="DISABLED" (
    echo 1. Enable LOQ Animation
) else (
    echo 1. Enable / Disable unavailable
    echo    Another Shell value exists.
)

echo 2. Checker
echo 3. Uninstaller
echo 4. Exit
echo.
choice /C 1234 /N /M "Select option: "

if errorlevel 4 exit /b
if errorlevel 3 goto uninstall
if errorlevel 2 goto checker
if errorlevel 1 goto toggle

:toggle
call :getstatus

if "%STATUS%"=="OTHER" (
    echo.
    echo [ERROR] Another Shell value exists.
    echo No changes made.
    pause
    goto menu
)

if "%STATUS%"=="ENABLED" (
    reg delete "%KEY%" /v Shell /f
    if errorlevel 1 (
        echo [ERROR] Could not disable animation.
    ) else (
        echo [OK] Animation disabled.
    )
) else (
    call :verifyfiles
    if errorlevel 1 (
        pause
        goto menu
    )

    reg add "%KEY%" /v Shell /t REG_SZ /d "%CUSTOM%" /f
    if errorlevel 1 (
        echo [ERROR] Could not enable animation.
    ) else (
        echo [OK] Animation enabled for next sign-in.
    )
)
pause
goto menu

:checker
cls
echo.
echo ================================================
echo                 LOQ CHECKER
echo ================================================
echo.

if exist "%DEST%" (
    echo [OK] Installation folder
) else (
    echo [MISSING] Installation folder
)

for %%F in (silentboot.vbs mpv.exe loq.mp4 sound.mp3) do (
    if exist "%DEST%\%%F" (
        echo [OK] %%F
    ) else (
        echo [MISSING] %%F
    )
)

if exist "%~f0" echo [OK] Configurer
if exist "%SHORTCUT%" echo [OK] Desktop shortcut

call :getstatus
echo.
if "%STATUS%"=="ENABLED" (
    echo [STATUS] LOQ Animation ENABLED
) else if "%STATUS%"=="DISABLED" (
    echo [STATUS] LOQ Animation DISABLED
) else (
    echo [WARNING] Different Shell value detected
)
echo.
pause
goto menu

:uninstall
cls
echo.
echo ================================================
echo                LOQ UNINSTALLER
echo ================================================
echo.
echo This removes:
echo - LOQ Shell registry value
echo - Desktop shortcut
echo - Complete C:\BootVideo folder
echo.
choice /C YN /N /M "Confirm uninstall? [Y/N]: "
if errorlevel 2 goto menu

call :getstatus

if "%STATUS%"=="OTHER" (
    echo.
    echo [ERROR] Different Shell value detected.
    echo Uninstall cancelled to protect it.
    pause
    goto menu
)

if "%STATUS%"=="ENABLED" (
    reg delete "%KEY%" /v Shell /f
    if errorlevel 1 (
        echo [ERROR] Registry cleanup failed.
        pause
        goto menu
    )
)

REM Create cleanup script outside installation directory
set "CLEANUP=%TEMP%\LOQ_Cleanup_%RANDOM%%RANDOM%.cmd"

(
    echo @echo off
    echo timeout /t 2 /nobreak ^>nul
    echo del /f /q "%SHORTCUT%" ^>nul 2^>^&1
    echo rmdir /s /q "C:\BootVideo"
    echo if exist "C:\BootVideo" echo [ERROR] Folder could not be removed.
    echo del /f /q "%%~f0"
) > "%CLEANUP%"

echo.
echo [OK] Registry handled.
echo Closing Configurer and removing installation...

cd /d "%TEMP%"
start "" /min cmd.exe /c ""%CLEANUP%""
exit /b

:getstatus
set "STATUS=DISABLED"
set "CURRENT="
set "CURRENT_NORMALIZED="
set "CUSTOM_NORMALIZED="

for /f "tokens=2,*" %%A in ('reg query "%KEY%" /v Shell 2^>nul ^| findstr /i "REG_SZ"') do set "CURRENT=%%B"

if not defined CURRENT exit /b

REM Ignore quotation-mark differences when comparing commands
set "CURRENT_NORMALIZED=%CURRENT:"=%"
set "CUSTOM_NORMALIZED=%CUSTOM:"=%"

if /i "%CURRENT_NORMALIZED%"=="%CUSTOM_NORMALIZED%" (
    set "STATUS=ENABLED"
) else (
    set "STATUS=OTHER"
)
exit /b

:verifyfiles
for %%F in (silentboot.vbs mpv.exe loq.mp4 sound.mp3) do (
    if not exist "%DEST%\%%F" (
        echo [ERROR] Missing required file: %%F
        exit /b 1
    )
)
exit /b 0
