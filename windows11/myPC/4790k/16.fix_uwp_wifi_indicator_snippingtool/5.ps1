# 1. Check CoreMessagingRegistrar and BrokerInfrastructure (critical for Win11 Settings & Tray)
$coreSvcs = @("CoreMessagingRegistrar", "BrokerInfrastructure", "SystemEventsBroker", "TimeBrokerSvc", "OneSyncSvc")
foreach ($s in $coreSvcs) {
    $svc = Get-Service -Name $s -ErrorAction SilentlyContinue
    if ($svc) {
        if ($svc.StartType -eq 'Disabled') { Set-Service -Name $s -StartupType Automatic -ErrorAction SilentlyContinue }
        Start-Service -Name $s -ErrorAction SilentlyContinue
        Write-Host "$($svc.Name): $($svc.Status) ($($svc.StartType))"
    }
}

# 2. Check UWP shell packages properly
Get-AppxPackage | Where-Object { $_.Name -match "ShellExperienceHost|immersivecontrolpanel|Windows.Client" } | Format-Table Name, Status -AutoSize

# 3. Check ACL permissions on NetworkList registry key (why netprofm stays in "Identifying...")
$acl = Get-Acl "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList"
$acl.Access | Where-Object { $_.IdentityReference -match "netprofm|NlaSvc|LOCAL SERVICE|NETWORK SERVICE|SYSTEM" } | Format-Table IdentityReference, RegistryRights, AccessControlType -AutoSize
