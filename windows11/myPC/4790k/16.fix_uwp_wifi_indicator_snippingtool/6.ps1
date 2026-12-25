# 1. Restore full ACL permissions on NetworkList (and all subkeys) for NlaSvc, netprofm, SYSTEM, LOCAL SERVICE
$regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList", [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, [System.Security.AccessControl.RegistryRights]::ChangePermissions)
$acl = $regKey.GetAccessControl()

$identities = @("NT SERVICE\NlaSvc", "NT SERVICE\netprofm", "NT AUTHORITY\SYSTEM", "NT AUTHORITY\LOCAL SERVICE")
foreach ($id in $identities) {
    $rule = New-Object System.Security.AccessControl.RegistryAccessRule(
        $id,
        "FullControl",
        "ContainerInherit,ObjectInherit",
        "None",
        "Allow"
    )
    $acl.SetAccessRule($rule)
}
$regKey.SetAccessControl($acl)
$regKey.Close()
Write-Host "ACL restored on NetworkList." -ForegroundColor Green

# 2. Re-register MicrosoftWindows.Client.CBS (renders Win11 Quick Settings, Network flyout & ms-settings handlers)
Get-AppxPackage -AllUsers MicrosoftWindows.Client.CBS | ForEach-Object {
    Write-Host "Registering $($_.Name)..."
    Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
}

# 3. Force restart NlaSvc and netprofm via PID kill so they pick up new permissions
foreach ($svcName in @("NlaSvc", "netprofm")) {
    $svcPid = (Get-CimInstance Win32_Service -Filter "Name='$svcName'").ProcessId
    if ($svcPid -gt 0) { Stop-Process -Id $svcPid -Force -ErrorAction SilentlyContinue }
}
Start-Sleep -Seconds 3
Start-Service -Name "NlaSvc" -ErrorAction SilentlyContinue
Start-Service -Name "netprofm" -ErrorAction SilentlyContinue

# 4. Restart Explorer to reload taskbar tray
Stop-Process -Name explorer -Force

# 5. Check if "Идентификация..." finally changed to "G75"
Start-Sleep -Seconds 4
Get-NetConnectionProfile | Format-Table Name, InterfaceAlias, NetworkCategory, IPv4Connectivity -AutoSize
