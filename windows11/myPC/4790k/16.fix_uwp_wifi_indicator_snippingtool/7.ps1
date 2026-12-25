# 1. Reset Quick Settings (Win+A) tile layout so Wi-Fi & Network tiles appear
$qaPaths = @(
    "HKCU:\Control Panel\Quick Actions\Control Center\Unpinned",
    "HKCU:\Control Panel\Quick Actions\Control Center\QuickActionsStateCapture"
)
foreach ($p in $qaPaths) {
    if (Test-Path $p) {
        Remove-Item -Path $p -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 2. Ensure Radio Management & Network UI broker services are running
$uiSvcs = @("RmSvc", "WlanSvc", "NcbService", "netprofm")
foreach ($s in $uiSvcs) {
    Set-Service -Name $s -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service -Name $s -ErrorAction SilentlyContinue
}

# 3. Restart Quick Settings host processes and Explorer
Get-Process -Name "ShellHost", "ShellExperienceHost", "SystemSettingsBroker", "explorer" -ErrorAction SilentlyContinue | Stop-Process -Force
