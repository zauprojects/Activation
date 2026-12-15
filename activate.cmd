
@echo off
setlocal
color 0A
title Activation Tool
cls

set "BASE=https://raw.githubusercontent.com/zauprojects/Activation/main"
set "WORK=%TEMP%\ActivationTool"

if not exist "%WORK%" mkdir "%WORK%"

echo.
echo ============================================
echo             ACTIVATION TOOL
echo ============================================
echo.

REM ============================================
REM STEP 1: DOWNLOAD ACTIVATE0
REM ============================================

echo [1/8] Downloading Activate0.zip...

curl.exe -fL --retry 5 --retry-delay 2 ^
--connect-timeout 30 ^
--progress-bar ^
-o "%WORK%\Activate0.zip" "%BASE%/Activate0.zip"

if errorlevel 1 goto download_error

REM ============================================
REM STEP 2: EXTRACT ACTIVATE0
REM ============================================

echo.
echo [2/8] Extracting Activate0...

powershell -NoProfile -Command "Expand-Archive -LiteralPath '%WORK%\Activate0.zip' -DestinationPath '%WORK%\Activate0' -Force"

if errorlevel 1 goto extract_error

if not exist "%WORK%\Activate0\Activate0.exe" goto file_error

REM ============================================
REM STEP 3: RUN ACTIVATE0
REM ============================================

echo.
echo [3/8] Running Activate0.exe...
echo Please wait until it finishes.

start /wait "" "%WORK%\Activate0\Activate0.exe"

REM ============================================
REM STEP 4: DELETE ACTIVATE0 FILES
REM ============================================

echo.
echo [4/8] Removing Activate0 temporary files...

rmdir /s /q "%WORK%\Activate0" >nul 2>&1
del /f /q "%WORK%\Activate0.zip" >nul 2>&1

REM ============================================
REM STEP 5: DOWNLOAD ACTIVATE
REM ============================================

echo.
echo [5/8] Downloading Activate.zip...

curl.exe -fL --retry 5 --retry-delay 2 ^
--connect-timeout 30 ^
--progress-bar ^
-o "%WORK%\Activate.zip" "%BASE%/Activate.zip"

if errorlevel 1 goto download_error

REM ============================================
REM STEP 6: EXTRACT ACTIVATE
REM ============================================

echo.
echo [6/8] Extracting Activate...

powershell -NoProfile -Command "Expand-Archive -LiteralPath '%WORK%\Activate.zip' -DestinationPath '%WORK%\Activate' -Force"

if errorlevel 1 goto extract_error

if not exist "%WORK%\Activate\Activate.exe" goto file_error

REM ============================================
REM STEP 7: RUN ACTIVATE
REM ============================================

echo.
echo [7/8] Running Activate.exe...
echo Please wait until it finishes.

start /wait "" "%WORK%\Activate\Activate.exe"

REM ============================================
REM STEP 8: DELETE ALL TEMPORARY FILES
REM ============================================

echo.
echo [8/8] Cleaning temporary files...

rmdir /s /q "%WORK%\Activate" >nul 2>&1
del /f /q "%WORK%\Activate.zip" >nul 2>&1

rmdir /s /q "%WORK%" >nul 2>&1

echo.
echo ============================================
echo          PROCESS COMPLETED!
echo ============================================
echo.

pause
exit /b 0

REM ============================================
REM ERROR HANDLING
REM ============================================

:download_error
echo.
echo ERROR: Download failed!
goto cleanup_error

:extract_error
echo.
echo ERROR: ZIP extraction failed!
goto cleanup_error

:file_error
echo.
echo ERROR: Required EXE file not found!
goto cleanup_error

:cleanup_error
echo.
echo Cleaning temporary files...

rmdir /s /q "%WORK%" >nul 2>&1

echo Process stopped due to an error.
pause
exit /b 1
