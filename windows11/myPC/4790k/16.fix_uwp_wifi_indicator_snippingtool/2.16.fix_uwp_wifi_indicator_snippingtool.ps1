# 1. Kill hung lfsvc if stuck in StartPending
$lfsvcPid = (Get-CimInstance Win32_Service -Filter "Name='lfsvc'").ProcessId
if ($lfsvcPid -gt 0) { Stop-Process -Id $lfsvcPid -Force -ErrorAction SilentlyContinue }

# 2. Restart WLAN and Network services
Restart-Service -Name "WlanSvc" -Force
Start-Sleep -Seconds 2
$netprofmPid = (Get-CimInstance Win32_Service -Filter "Name='netprofm'").ProcessId
if ($netprofmPid -gt 0) { Stop-Process -Id $netprofmPid -Force -ErrorAction SilentlyContinue }

# 3. Restart ShellExperienceHost and Explorer to reload UWP flyouts & tray
Get-Process -Name "ShellExperienceHost", "StartMenuExperienceHost", "explorer" -ErrorAction SilentlyContinue | Stop-Process -Force

# 4. Check WLAN & profile immediately
Start-Sleep -Seconds 3
netsh wlan show interfaces
Get-NetConnectionProfile | Format-Table Name, InterfaceAlias, NetworkCategory, IPv4Connectivity -AutoSize
