# 1. Check and start Capability Access Manager Service (camsvc) & Device Association
$cams = @("camsvc", "DeviceAssociationService", "DsmSvc")
foreach ($s in $cams) {
    $svc = Get-Service -Name $s -ErrorAction SilentlyContinue
    if ($svc) {
        Set-Service -Name $s -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name $s -ErrorAction SilentlyContinue
        Write-Host "$($svc.Name): $($svc.Status) (StartType: $($svc.StartType))"
    }
}

# 2. Check lfsvc status right now without hanging
Get-Service -Name "lfsvc" | Format-Table Name, Status, StartType -AutoSize

# 3. Check if SystemSettings.exe exists and is intact
Test-Path "$env:WINDIR\ImmersiveControlPanel\SystemSettings.exe"

# 4. Check WLAN error vs profile
netsh wlan show interfaces
