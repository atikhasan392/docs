@echo off
setlocal EnableExtensions
title Windows 11 - App Debloater

:: Administrator check
fltmc >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Administrator privileges required.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo       WINDOWS 11 APP DEBLOATER
echo ==========================================
echo.

:: Extract embedded PowerShell script
set "PSFILE=%TEMP%\Win11Debloat_%RANDOM%_%RANDOM%.ps1"
set "SCRIPT_LINE="

for /f "tokens=1 delims=:" %%N in ('findstr /n /c:":__POWERSHELL_SCRIPT__" "%~f0"') do (
    set "SCRIPT_LINE=%%N"
)

if not defined SCRIPT_LINE (
    echo [ERROR] PowerShell script section not found.
    pause
    exit /b 1
)

more +%SCRIPT_LINE% "%~f0" > "%PSFILE%"

if not exist "%PSFILE%" (
    echo [ERROR] Could not create temporary script.
    pause
    exit /b 1
)

:: Execute
powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PSFILE%"

set "RESULT=%ERRORLEVEL%"

:: Cleanup temporary script
del /f /q "%PSFILE%" >nul 2>&1

echo.
if "%RESULT%"=="0" (
    echo [SUCCESS] All operations completed.
) else if "%RESULT%"=="2" (
    echo [WARNING] Some operations failed.
) else (
    echo [ERROR] Execution failed. Code: %RESULT%
)

echo.
pause
exit /b %RESULT%

:__POWERSHELL_SCRIPT__

$ErrorActionPreference = 'Stop'

$apps = @(
    'Clipchamp.Clipchamp',
    'Microsoft.WindowsFeedbackHub',
    'Microsoft.GetHelp',
    'Microsoft.OutlookForWindows',
    'Microsoft.PowerAutomateDesktop',
    'Microsoft.Todos',
    'Microsoft.BingNews',
    'Microsoft.BingSearch',
    'Microsoft.BingWeather',
    'MicrosoftWindows.CrossDevice',
    'Microsoft.YourPhone',
    'Microsoft.GamingApp',
    'Microsoft.XboxGamingOverlay',
    'Microsoft.XboxIdentityProvider',
    'Microsoft.Xbox.TCUI',
    'Microsoft.XboxSpeechToTextOverlay',
    'Microsoft.MicrosoftSolitaireCollection',
    'Microsoft.ZuneMusic',
    'Microsoft.AV1VideoExtension',
    'Microsoft.AVCEncoderVideoExtension',
    'Microsoft.HEVCVideoExtension',
    'Microsoft.MPEG2VideoExtension',
    'Microsoft.VP9VideoExtensions',
    'Microsoft.WindowsCamera',
    'MicrosoftCorporationII.QuickAssist',
    'Microsoft.WindowsSoundRecorder',
    'Microsoft.MicrosoftStickyNotes',
    'Microsoft.Windows.DevHome',
    'Microsoft.WindowsAlarms',
    'Microsoft.WebMediaExtensions'
)

$script:Success = 0
$script:Skipped = 0
$script:Failed = 0

function Write-Success($Message) {
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
    $script:Success++
}

function Write-Skip($Message) {
    Write-Host "[SKIP] $Message" -ForegroundColor DarkGray
    $script:Skipped++
}

function Write-Failed($Message, $ErrorMessage) {
    Write-Host "[FAILED] $Message" -ForegroundColor Red
    Write-Host "         $ErrorMessage" -ForegroundColor DarkRed
    $script:Failed++
}

Write-Host '[INFO] Initializing package inventory...' -ForegroundColor Cyan

try {
    $provisioned = @(Get-AppxProvisionedPackage -Online -ErrorAction Stop)
    $installed = @(Get-AppxPackage -AllUsers -ErrorAction Stop)
}
catch {
    Write-Host "[FATAL] Inventory failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# ============================================================
# REMOVE PROVISIONED PACKAGES
# ============================================================

Write-Host ''
Write-Host '--- PROVISIONED PACKAGES ---' -ForegroundColor Cyan

foreach ($app in $apps) {

    $packages = @($provisioned | Where-Object {
        $_.DisplayName -eq $app
    })

    if ($packages.Count -eq 0) {
        Write-Skip "$app (Not provisioned)"
        continue
    }

    foreach ($pkg in $packages) {

        try {
            Remove-AppxProvisionedPackage `
                -Online `
                -PackageName $pkg.PackageName `
                -ErrorAction Stop | Out-Null
        }
        catch {
            $operationError = $_.Exception.Message
        }

        try {
            $remaining = @(Get-AppxProvisionedPackage -Online -ErrorAction Stop |
                Where-Object {
                    $_.PackageName -eq $pkg.PackageName
                })

            if ($remaining.Count -eq 0) {
                Write-Success "$app (Provisioned package removed)"
            }
            elseif ($operationError) {
                Write-Failed "$app (Provisioned)" $operationError
            }
            else {
                Write-Failed "$app (Provisioned)" 'Package still exists after removal.'
            }
        }
        catch {
            Write-Failed "$app (Verification)" $_.Exception.Message
        }

        Remove-Variable operationError -ErrorAction SilentlyContinue
    }
}

# ============================================================
# REMOVE INSTALLED PACKAGES
# ============================================================

Write-Host ''
Write-Host '--- INSTALLED PACKAGES ---' -ForegroundColor Cyan

foreach ($app in $apps) {

    try {
        $packages = @(Get-AppxPackage -AllUsers -Name $app -ErrorAction Stop)
    }
    catch {
        Write-Failed "$app (Inventory)" $_.Exception.Message
        continue
    }

    if ($packages.Count -eq 0) {
        Write-Skip "$app (Not installed)"
        continue
    }

    foreach ($pkg in $packages) {

        try {
            Remove-AppxPackage `
                -Package $pkg.PackageFullName `
                -AllUsers `
                -ErrorAction Stop
        }
        catch {
            $operationError = $_.Exception.Message
        }

        try {
            $remaining = @(Get-AppxPackage -AllUsers -ErrorAction Stop |
                Where-Object {
                    $_.PackageFullName -eq $pkg.PackageFullName
                })

            if ($remaining.Count -eq 0) {
                Write-Success "$app (Installed package removed)"
            }
            elseif ($operationError) {
                Write-Failed "$app (Installed)" $operationError
            }
            else {
                Write-Failed "$app (Installed)" 'Package still exists after removal.'
            }
        }
        catch {
            Write-Failed "$app (Verification)" $_.Exception.Message
        }

        Remove-Variable operationError -ErrorAction SilentlyContinue
    }
}

# ============================================================
# FINAL SUMMARY
# ============================================================

Write-Host ''
Write-Host '==========================================' -ForegroundColor Cyan
Write-Host '             DEBLOAT SUMMARY'
Write-Host '==========================================' -ForegroundColor Cyan

Write-Host "SUCCESS : $script:Success" -ForegroundColor Green
Write-Host "SKIPPED : $script:Skipped" -ForegroundColor Yellow
Write-Host "FAILED  : $script:Failed" -ForegroundColor Red

Write-Host '==========================================' -ForegroundColor Cyan

if ($script:Failed -gt 0) {
    exit 2
}

exit 0
