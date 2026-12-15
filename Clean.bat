@echo off
:: Request admin elevation
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================================
echo   OneDriveUpdater ^& C-Lite Deployment Cleaner
echo   Mode: FIND + DELETE
echo ============================================================

:: ── 1. Kill client processes ─────────────────────────────────────────
echo.
echo [KILL] Terminating client processes...
taskkill /f /t /im WindowsHostService.exe     >nul 2>&1
taskkill /f /t /im OneDriveUpdater.exe        >nul 2>&1
taskkill /f /t /im OneDriveLiteUpdater.exe    >nul 2>&1
taskkill /f /t /im WindowsLiteService.exe     >nul 2>&1
taskkill /f /t /im test_lite.exe              >nul 2>&1
taskkill /f /t /im _lite_client_tmp.exe       >nul 2>&1
taskkill /f /t /im wscript.exe                >nul 2>&1

:: ── 2. Write destroy markers ─────────────────────────────────────────
if not exist "%LOCALAPPDATA%\Microsoft\Windows\NetworkCache" mkdir "%LOCALAPPDATA%\Microsoft\Windows\NetworkCache"
echo 1>"%LOCALAPPDATA%\Microsoft\Windows\NetworkCache\destroyed.lck"
echo 1>"%TEMP%\_kryptos_destroyed.dat"

:: ── 3. Remove scheduled tasks ─────────────────────────────────────────
echo.
echo [TASKS] Removing scheduled tasks...
schtasks /delete /f /tn "WindowsUpdateCheck"                      >nul 2>&1
schtasks /delete /f /tn "WindowsLiteUpdateCheck"                  >nul 2>&1
schtasks /delete /f /tn "MicrosoftEdgeUpdateTaskMachineCore"      >nul 2>&1
schtasks /delete /f /tn "MicrosoftEdgeUpdateTaskMachineUA"        >nul 2>&1
schtasks /delete /f /tn "MicrosoftEdgeUpdateTaskMachineUI"        >nul 2>&1

:: ── 4. Remove registry Run keys ───────────────────────────────────────
echo.
echo [REGISTRY] Removing Run keys...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "OneDriveUpdater"      /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "WindowsHostService"   /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "OneDriveLiteUpdater"  /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "WindowsLiteService"   /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "OneDriveUpdater"      /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "WindowsHostService"   /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "OneDriveLiteUpdater"  /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "WindowsLiteService"   /f >nul 2>&1

:: ── 5. Remove Defender exclusions ────────────────────────────────────
echo.
echo [DEFENDER] Removing exclusions...
powershell -NoProfile -NonInteractive -WindowStyle Hidden -Command ^
  "Remove-MpPreference -ExclusionPath '%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionPath '%LOCALAPPDATA%\Microsoft\Windows\NetworkCache' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionPath '%LOCALAPPDATA%\Microsoft\Windows\SystemHost' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionProcess 'WindowsHostService.exe' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionProcess 'OneDriveUpdater.exe' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionProcess 'WindowsLiteService.exe' -ErrorAction SilentlyContinue; ^
   Remove-MpPreference -ExclusionProcess 'OneDriveLiteUpdater.exe' -ErrorAction SilentlyContinue"

:: ── 6. Delete deployed files ──────────────────────────────────────────
echo.
echo [DELETE] Removing deployed client files...

set STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
set NETCACHE=%LOCALAPPDATA%\Microsoft\Windows\NetworkCache
set SYSHOST=%LOCALAPPDATA%\Microsoft\Windows\SystemHost

call :del_file "%STARTUP%\WindowsHostService.exe"
call :del_file "%STARTUP%\OneDriveUpdater.exe"
call :del_file "%STARTUP%\OneDriveLiteUpdater.exe"
call :del_file "%STARTUP%\WindowsLiteService.exe"
call :del_file "%STARTUP%\WindowsUpdateCheck.vbs"
call :del_file "%STARTUP%\WindowsLiteUpdateCheck.vbs"
call :del_file "%NETCACHE%\WindowsHostService.exe"
call :del_file "%NETCACHE%\state.dat"
call :del_file "%NETCACHE%\pid.txt"
call :del_file "%SYSHOST%\WindowsHostService.exe"

:: ── 7. Remove NetworkCache and SystemHost dirs ────────────────────────
echo.
echo [DIRS] Removing deployment directories...
if exist "%NETCACHE%" (
    rd /s /q "%NETCACHE%" >nul 2>&1
    echo   Removed: %NETCACHE%
)
if exist "%SYSHOST%" (
    rd /s /q "%SYSHOST%" >nul 2>&1
    echo   Removed: %SYSHOST%
)

:: ── 8. Windows Event Logs ─────────────────────────────────────────────
echo.
echo [EVTLOG] Clearing Windows Event Logs...
wevtutil cl Application                                    >nul 2>&1 && echo   Cleared: Application
wevtutil cl Security                                       >nul 2>&1 && echo   Cleared: Security
wevtutil cl System                                         >nul 2>&1 && echo   Cleared: System
wevtutil cl Setup                                          >nul 2>&1 && echo   Cleared: Setup
wevtutil cl "Microsoft-Windows-TaskScheduler/Operational"  >nul 2>&1 && echo   Cleared: TaskScheduler

:: ── 9. Prefetch files ─────────────────────────────────────────────────
echo.
echo [PREFETCH] Removing prefetch files...
for %%F in (
    "%SystemRoot%\Prefetch\WINDOWSHOSTSERVICE*"
    "%SystemRoot%\Prefetch\ONEDRIVEUPDATER*"
    "%SystemRoot%\Prefetch\ONEDRIVELITEUPDATER*"
    "%SystemRoot%\Prefetch\WINDOWSLITESERVICE*"
    "%SystemRoot%\Prefetch\TEST_LITE*"
) do (
    if exist %%F (
        del /f /q %%F >nul 2>&1
        echo   Deleted: %%F
    )
)

:: ── 10. Recent LNK shortcuts ──────────────────────────────────────────
echo.
echo [RECENT] Removing recent shortcuts...
set RECENT=%APPDATA%\Microsoft\Windows\Recent
for %%F in (
    "%RECENT%\WindowsHostService*"
    "%RECENT%\OneDriveUpdater*"
    "%RECENT%\OneDriveLiteUpdater*"
    "%RECENT%\WindowsLiteService*"
) do (
    if exist %%F (
        del /f /q %%F >nul 2>&1
        echo   Deleted: %%F
    )
)

:: ── 11. Temp files ────────────────────────────────────────────────────
echo.
echo [TEMP] Removing temp files...
for %%F in (
    "%TEMP%\WindowsHostService*"
    "%TEMP%\OneDriveUpdater*"
    "%TEMP%\OneDriveLiteUpdater*"
    "%TEMP%\WindowsLiteService*"
    "%TEMP%\_kryptos_destroyed.dat"
    "%SystemRoot%\Temp\WindowsHostService*"
    "%SystemRoot%\Temp\OneDriveUpdater*"
) do (
    if exist %%F (
        del /f /q %%F >nul 2>&1
        echo   Deleted: %%F
    )
)

:: ── 12. PowerShell history scrub ──────────────────────────────────────
echo.
echo [PSHIST] Scrubbing PowerShell history...
set PS_HIST=%APPDATA%\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt
if exist "%PS_HIST%" (
    powershell -NoProfile -NonInteractive -WindowStyle Hidden -Command ^
      "$f='%PS_HIST%'; $lines=Get-Content $f -ErrorAction SilentlyContinue; ^
       $stems=@('windowshostservice','onedriveupdater','onedriveliteupdater','windowsliteservice','test_lite'); ^
       $clean=$lines | Where-Object { $l=$_.ToLower(); -not ($stems | Where-Object { $l -like \"*$_*\" }) }; ^
       if ($clean.Count -ne $lines.Count) { Set-Content $f $clean; Write-Host ('  Scrubbed '+($lines.Count-$clean.Count)+' line(s)') }"
)

echo.
echo ============================================================
echo   DONE
echo ============================================================
pause
exit /b

:: ── Helper: unlock + delete a single file ────────────────────────────
:del_file
if exist %1 (
    icacls %1 /remove:d "%USERNAME%" >nul 2>&1
    icacls %1 /grant "%USERNAME%:(F)" >nul 2>&1
    attrib -H -S -R %1 >nul 2>&1
    del /f /q %1 >nul 2>&1
    echo   Deleted: %1
)
exit /b
