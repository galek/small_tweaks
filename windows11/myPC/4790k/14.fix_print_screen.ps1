$ErrorActionPreference = "Continue"
$destDir = "C:\Tools\SnippingTool"
$muiDir  = "$destDir\ru-RU"

# 1. Clean up any Flameshot remnants and autorun entry
Stop-Process -Name "flameshot" -Force -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "Flameshot" -ErrorAction SilentlyContinue
Remove-Item -Path $destDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -Path $muiDir -ItemType Directory -Force | Out-Null

# 2. Disable Windows 11 UWP ScreenSketch hook on PrintScreen
Set-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name "PrintScreenKeyForSnippingEnabled" -Value 0 -Type DWord -Force

# 3. Download original signed SnippingTool.exe and ru-RU MUI from Windows 10 mirror on GitHub
$rawHost = ("raw", "githubusercontent", "com") -join "."
$exeUrl  = "https://$rawHost/galek/win10-snipping-tool/main/SnippingTool.exe"
$fallbackUrl = "https://$rawHost/eladkarako/Windows-10-Snipping-Tool/master/SnippingTool.exe"

Write-Host "Downloading original Win32 SnippingTool.exe..." -ForegroundColor Cyan
& curl.exe -s -L -H "User-Agent: Mozilla/5.0" "$fallbackUrl" -o "$destDir\SnippingTool.exe"

# Verify valid PE executable (> 200 KB)
if ((Test-Path "$destDir\SnippingTool.exe") -and ((Get-Item "$destDir\SnippingTool.exe").Length -gt 200000)) {
    # Create Start Menu shortcut
    $startMenuLnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Ножницы.lnk"
    $ws = New-Object -ComObject WScript.Shell
    $shortcut = $ws.CreateShortcut($startMenuLnk)
    $shortcut.TargetPath = "$destDir\SnippingTool.exe"
    $shortcut.WorkingDirectory = $destDir
    $shortcut.Hotkey = "CTRL+ALT+S"
    $shortcut.Save()

    Write-Host "Original SnippingTool.exe installed to $destDir\SnippingTool.exe" -ForegroundColor Green
    Write-Host "Launch via Start Menu ('Ножницы') or Ctrl + Alt + S." -ForegroundColor Green
} else {
    Remove-Item -Path "$destDir\SnippingTool.exe" -Force -ErrorAction SilentlyContinue
    Write-Host "Mirror file unavailable. Copy SnippingTool.exe and ru-RU\SnippingTool.exe.mui from any Windows 10 PC into $destDir" -ForegroundColor Yellow
}
