@echo off
setlocal EnableDelayedExpansion
title Windows Ultra Deep Cleaner Pro
color 0B

:: Auto-request Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: Function to get exact free bytes on C: drive
call :GetFreeBytes INITIAL_BYTES
for /f %%a in ('powershell -NoProfile -Command "[math]::Round(%INITIAL_BYTES% / 1GB, 2)"') do set "FREE_BEFORE=%%a"

cls
echo ============================================================================
echo   WINDOWS ULTRA DEEP CLEANER PRO (Cache, Locks, Dumps ^& Logs)
echo ============================================================================
echo   Free Space Before Cleanup : %FREE_BEFORE% GB
echo ============================================================================
echo.

:: [1/9] User & System Temp
call :GetFreeBytes STEP_START
echo [1/9] Cleaning User ^& System Temp + Orphaned Lock Files...
for %%D in ("%TEMP%" "C:\Windows\Temp") do (
    if exist "%%~D" (
        del /s /f /q "%%~D\*.*" >nul 2>&1
        for /d %%p in ("%%~D\*") do rmdir "%%p" /s /q >nul 2>&1
    )
)
call :ReportStep %STEP_START%

:: [2/9] Windows Update & Delivery Optimization
call :GetFreeBytes STEP_START
echo [2/9] Cleaning Windows Update ^& Delivery Optimization Cache...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop dosvc >nul 2>&1
del /s /f /q "C:\Windows\SoftwareDistribution\Download\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\SoftwareDistribution\Download\*") do rmdir "%%p" /s /q >nul 2>&1
del /s /f /q "C:\Windows\SoftwareDistribution\DeliveryOptimization\*.*" >nul 2>&1
powershell -NoProfile -Command "Delete-DeliveryOptimizationCache -Force" >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1
net start dosvc >nul 2>&1
call :ReportStep %STEP_START%

:: [3/9] Crash Dumps & WER
call :GetFreeBytes STEP_START
echo [3/9] Cleaning Crash Dumps ^& Windows Error Reporting (WER)...
del /s /f /q "C:\Windows\Minidump\*.*" >nul 2>&1
del /f /q "C:\Windows\MEMORY.DMP" >nul 2>&1
del /s /f /q "%LocalAppData%\CrashDumps\*.*" >nul 2>&1
del /s /f /q "C:\ProgramData\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /f /q "C:\ProgramData\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\Microsoft\Windows\WER\*.*" >nul 2>&1
call :ReportStep %STEP_START%

:: [4/9] DirectX & GPU Shader Caches
call :GetFreeBytes STEP_START
echo [4/9] Cleaning DirectX ^& GPU Shader Caches (NVIDIA/AMD/Intel)...
del /s /f /q "%LocalAppData%\D3DSCache\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\NVIDIA\DXCache\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\NVIDIA\GLCache\*.*" >nul 2>&1
del /s /f /q "%ProgramData%\NVIDIA Corporation\NV_Cache\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\AMD\DxCache\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\AMD\GLCache\*.*" >nul 2>&1
del /s /f /q "%LocalAppData%\Intel\ShaderCache\*.*" >nul 2>&1
call :ReportStep %STEP_START%

:: [5/9] Prefetch, Thumbnail, Icon & Font Caches
call :GetFreeBytes STEP_START
echo [5/9] Cleaning Prefetch, Thumbnail, Icon ^& Font Caches...
del /s /f /q "C:\Windows\Prefetch\*.*" >nul 2>&1
del /f /s /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /s /q "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
net stop FontCache >nul 2>&1
del /f /s /q "C:\Windows\ServiceProfiles\LocalService\AppData\Local\FontCache\*FontCache*" >nul 2>&1
net start FontCache >nul 2>&1
call :ReportStep %STEP_START%

:: [6/9] System, Setup, Defender & Event Logs
call :GetFreeBytes STEP_START
echo [6/9] Cleaning All System, Setup, Defender ^& Event Logs...
del /s /f /q "C:\Windows\Logs\*.*" >nul 2>&1
del /s /f /q "C:\Windows\System32\LogFiles\*.*" >nul 2>&1
del /s /f /q "C:\Windows\Panther\*.log" >nul 2>&1
del /f /q "C:\Windows\INF\setupapi.*.log" >nul 2>&1
del /f /q "C:\Windows\*.log" "C:\Windows\*.tmp" >nul 2>&1
del /s /f /q "C:\ProgramData\Microsoft\Windows Defender\Scans\History\Results\*.*" >nul 2>&1
for /F "tokens=*" %%G in ('wevtutil.exe el') do wevtutil.exe cl "%%G" >nul 2>&1
call :ReportStep %STEP_START%

:: [7/9] Network, DNS & ARP Caches
call :GetFreeBytes STEP_START
echo [7/9] Flushing Network, DNS ^& ARP Caches...
ipconfig /flushdns >nul 2>&1
netsh interface ip delete arpcache >nul 2>&1
echo       -^> Status: Network ^& DNS tables flushed successfully.
echo.

:: [8/9] WinSxS Component Store
call :GetFreeBytes STEP_START
echo [8/9] Deep Cleaning WinSxS Component Store (May take 1-2 mins)...
Dism.exe /online /Cleanup-Image /StartComponentCleanup /ResetBase >nul 2>&1
call :ReportStep %STEP_START%

:: [9/9] Recycle Bin
call :GetFreeBytes STEP_START
echo [9/9] Emptying Recycle Bin...
powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1
call :ReportStep %STEP_START%

:: Final Summary Calculation
call :GetFreeBytes FINAL_BYTES
for /f "tokens=1,2,3" %%a in ('powershell -NoProfile -Command "$after=[math]::Round(%FINAL_BYTES%/1GB,2); $diffBytes=[math]::Max(0, (%FINAL_BYTES% - %INITIAL_BYTES%)); $diffMB=[math]::Round($diffBytes/1MB,2); $diffGB=[math]::Round($diffBytes/1GB,2); Write-Output \"$after $diffMB $diffGB\""') do (
    set "FREE_AFTER=%%a"
    set "TOTAL_MB=%%b"
    set "TOTAL_GB=%%c"
)

echo ============================================================================
echo   ULTRA DEEP CLEANUP COMPLETED!
echo ----------------------------------------------------------------------------
echo   Free Space Before : %FREE_BEFORE% GB
echo   Free Space After  : %FREE_AFTER% GB
echo   Total Freed Space : %TOTAL_MB% MB (%TOTAL_GB% GB)
echo ============================================================================
pause
exit /b

:: ================= HELPER FUNCTIONS =================
:GetFreeBytes
for /f %%a in ('powershell -NoProfile -Command "(Get-PSDrive C).Free"') do set "%~1=%%a"
exit /b

:ReportStep
call :GetFreeBytes STEP_END
for /f "tokens=1,2" %%a in ('powershell -NoProfile -Command "$diff=[math]::Max(0, (%STEP_END% - %~1)); $mb=[math]::Round($diff/1MB, 2); $gb=[math]::Round($diff/1GB, 3); Write-Output \"$mb $gb\""') do (
    echo       -^> Freed: %%a MB (%%b GB)
)
echo.
exit /b
