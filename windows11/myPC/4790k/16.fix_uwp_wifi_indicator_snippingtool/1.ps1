# 1. Check critical AppX/Shell services
$appxSvcs = @("AppXSvc", "StateRepository", "ClipSVC", "LicenseManager", "wlidsvc", "UserManager")
foreach ($svc in $appxSvcs) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        if ($s.StartType -eq 'Disabled') {
            Set-Service -Name $svc -StartupType Manual -ErrorAction SilentlyContinue
        }
        Start-Service -Name $svc -ErrorAction SilentlyContinue
        Write-Host "$($s.Name): $($s.Status) (StartType: $($s.StartType))"
    }
}

# 2. Force-enable Location Services directly via Registry (bypassing broken Settings UI)
$regLocations = @(
    @{ Path = "HKLM:\SYSTEM\CurrentControlSet\Services\lfsvc\Service\Configuration"; Name = "Status"; Value = 1 },
    @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}"; Name = "SensorPermissionState"; Value = 1 },
    @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"; Name = "Value"; Value = "Allow" },
    @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"; Name = "Value"; Value = "Allow" },
    @{ Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\DeviceAccess\Global\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}"; Name = "Value"; Value = "Allow" }
)

foreach ($item in $regLocations) {
    if (-not (Test-Path $item.Path)) { New-Item -Path $item.Path -Force | Out-Null }
    $type = if ($item.Value -is [int]) { "DWord" } else { "String" }
    Set-ItemProperty -Path $item.Path -Name $item.Name -Value $item.Value -Type $type -Force
}

# 3. Re-register SystemSettings and ShellExperienceHost packages
$pkgs = @("windows.immersivecontrolpanel", "Microsoft.Windows.ShellExperienceHost", "Microsoft.Windows.StartMenuExperienceHost")
foreach ($p in $pkgs) {
    Get-AppxPackage -AllUsers $p | ForEach-Object {
        Write-Host "Registering $($_.Name)..."
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml" -ErrorAction SilentlyContinue
    }
}
