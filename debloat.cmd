@echo off
title Windows 11 App Debloater
color 0A

:: Check Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Please run this file as Administrator.
    pause
    exit /b 1
)

echo.
echo Removing unwanted Windows apps...
echo.

:: Microsoft 365, Productivity & Communication
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Clipchamp* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *FeedbackHub* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *GetHelp* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *GetStarted* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Mail* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MicrosoftOfficeHub* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MSTeams* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *OutlookForWindows* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *PowerAutomate* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *PowerAutomateDesktop* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *SkypeApp* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *ToDo* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Todos* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Bing & Copilot
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *BingNews* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *BingSearch* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *BingWeather* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MicrosoftCopilot* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Phone & Cross-device
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *CrossDevice* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MobileDevices* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *PhoneLink* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *YourPhone* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Gaming
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *GamingApp* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *XboxLive* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *GameBar* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MicrosoftSolitaireCollection* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Solitaire* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *ZuneMusic* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Xbox packages
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.Xbox.TCUI | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.XboxGamingOverlay | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.XboxIdentityProvider | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.XboxSpeechToTextOverlay | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Media codecs
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.AV1VideoExtension | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.AVCEncoderVideoExtension | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.HEVCVideoExtension | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.MPEG2VideoExtension | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers Microsoft.VP9VideoExtensions | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

:: Utilities
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Calculator* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Camera* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *MixedReality* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *QuickAssist* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *SoundRecorder* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *StartExperiencesApp* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *StickyNotes* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *WebMediaExtensions* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *Windows.DevHome* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"
powershell -NoProfile -Command "Get-AppxPackage -AllUsers *WindowsAlarms* | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue"

echo.
echo Removing provisioned apps for new users...
echo.

:: Provisioned packages
powershell -NoProfile -Command "$patterns = @('*Clipchamp*','*FeedbackHub*','*GetHelp*','*GetStarted*','*Mail*','*MicrosoftOfficeHub*','*MSTeams*','*OutlookForWindows*','*PowerAutomate*','*PowerAutomateDesktop*','*SkypeApp*','*ToDo*','*Todos*','*BingNews*','*BingSearch*','*BingWeather*','*MicrosoftCopilot*','*CrossDevice*','*MobileDevices*','*PhoneLink*','*YourPhone*','*GamingApp*','*XboxLive*','*GameBar*','*MicrosoftSolitaireCollection*','*Solitaire*','*ZuneMusic*','Microsoft.Xbox.TCUI','Microsoft.XboxGamingOverlay','Microsoft.XboxIdentityProvider','Microsoft.XboxSpeechToTextOverlay','Microsoft.AV1VideoExtension','Microsoft.AVCEncoderVideoExtension','Microsoft.HEVCVideoExtension','Microsoft.MPEG2VideoExtension','Microsoft.VP9VideoExtensions','*Calculator*','*Camera*','*MixedReality*','*QuickAssist*','*SoundRecorder*','*StartExperiencesApp*','*StickyNotes*','*WebMediaExtensions*','*Windows.DevHome*','*WindowsAlarms*'); Get-AppxProvisionedPackage -Online | Where-Object { $name = $_.DisplayName; $patterns | Where-Object { $name -like $_ } } | ForEach-Object { Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue }"

echo.
echo ==========================================
echo        APP REMOVAL COMPLETED
echo ==========================================
echo.
echo Restart Windows to finish cleanup.
pause
