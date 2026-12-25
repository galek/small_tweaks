# 1. Disable modern Snipping Tool interception if UWP ScreenSketch was removed/disabled
# When set to 0, PrintScreen works natively via classic Windows clipboard capture (even without UWP apps!)
$kbPath = "HKCU:\Control Panel\Keyboard"
Set-ItemProperty -Path $kbPath -Name "PrintScreenKeyForSnippingEnabled" -Value 0 -Type DWord -Force

# 2. Ensure GameDVR / overlay hotkeys aren't blocking screenshot capture
$gameDvrPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"
if (Test-Path $gameDvrPath) {
    Set-ItemProperty -Path $gameDvrPath -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force
}

# 3. Restart Explorer to apply keyboard hook changes immediately
Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
Start-Process "explorer.exe"

Write-Host "PrintScreen restored to native Windows clipboard mode." -ForegroundColor Green
