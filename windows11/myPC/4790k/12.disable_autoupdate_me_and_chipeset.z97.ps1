# 1. Collect Hardware IDs specifically for Intel Z97 Chipset devices and Intel MEI (HECI1)
$targetDevices = Get-PnpDevice | Where-Object {
    $_.InstanceId -like "*VEN_8086&DEV_8CBA*" -or # Intel MEI (HECI1)
    $_.InstanceId -like "*VEN_8086&DEV_8C8*"  -or # SATA / RAID
    $_.InstanceId -like "*VEN_8086&DEV_8C9*"  -or # PCIe Root Ports 1-8
    $_.InstanceId -like "*VEN_8086&DEV_8CA*"  -or # USB EHCI / HD Audio / SMBus / Thermal
    $_.InstanceId -like "*VEN_8086&DEV_8CB*"  -or # USB xHCI / HECI2 / KT
    $_.InstanceId -like "*VEN_8086&DEV_8CC*"  -or # LPC Controller (Z97)
    $_.InstanceId -like "*VEN_8086&DEV_0C00*" -or # Haswell DRAM Controller
    $_.InstanceId -like "*VEN_8086&DEV_0C01*"     # Haswell PCIe x16 Controller
}

$hwIds = @()
foreach ($dev in $targetDevices) {
    $ids = (Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName "DEVPKEY_Device_HardwareIds" -ErrorAction SilentlyContinue).Data
    if ($ids) {
        # Take the most specific Hardware ID (last line, usually with REV)
        $hwIds += $ids[-1]
    }
}
$hwIds = $hwIds | Select-Object -Unique

if ($hwIds.Count -eq 0) {
    Write-Host "No matching Intel Z97 / MEI devices found." -ForegroundColor Red
    exit
}

# 2. Apply Group Policy restriction to block driver updates/reinstalls ONLY for these Hardware IDs
$restrPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions"
$denyPath  = "$restrPath\DenyDeviceIDs"

New-Item -Path $denyPath -Force | Out-Null
Set-ItemProperty -Path $restrPath -Name "DenyDeviceIDs" -Value 1 -Type DWord -Force
# Important: 0 = do NOT disable currently installed drivers, only block new installations/updates
Set-ItemProperty -Path $restrPath -Name "DenyDeviceIDsRetroactive" -Value 0 -Type DWord -Force

# Clear old entries in DenyDeviceIDs if any, and write collected IDs (1, 2, 3...)
Get-Item -Path $denyPath | Select-Object -ExpandProperty Property | ForEach-Object {
    Remove-ItemProperty -Path $denyPath -Name $_ -ErrorAction SilentlyContinue
}

$index = 1
foreach ($id in $hwIds) {
    New-ItemProperty -Path $denyPath -Name "$index" -Value $id -PropertyType String -Force | Out-Null
    Write-Host "Locked driver updates for: $id" -ForegroundColor DarkCyan
    $index++
}

# 3. Clear Windows Update download cache to drop previously failed Intel driver package (0x8024200B)
Stop-Service -Name "wuauserv", "bits" -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
Start-Service -Name "bits", "wuauserv" -ErrorAction SilentlyContinue

Write-Host "Done. Chipset and Intel MEI drivers are now locked against any updates." -ForegroundColor Green

# Apply policy immediately (otherwise it takes effect on next device install / reboot)
gpupdate /target:computer /force | Out-Null

# UNLOCK
#Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions" -Name "DenyDeviceIDs" -Value 0 -Type DWord -Force