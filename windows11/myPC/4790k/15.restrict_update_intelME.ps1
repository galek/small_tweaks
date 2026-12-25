# 1. Ищем Intel Management Engine Interface напрямую по InstanceId (PCI\VEN_8086)
$dev = Get-PnpDevice -Class System -Status OK | Where-Object {
    $_.InstanceId -like "PCI\VEN_8086*" -and $_.FriendlyName -like "*Management Engine*"
} | Select-Object -First 1

if (-not $dev) {
    Write-Warning "Устройство Intel Management Engine не найдено."
    return
}

# 2. Забираем его Hardware ID
$hwIds = (Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName "DEVPKEY_Device_HardwareIds").Data

# 3. Записываем запрет установки драйверов для этих ID в политику
$regPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions"
$denyPath = "$regPath\DenyDeviceIDs"

New-Item -Path $denyPath -Force | Out-Null
New-ItemProperty -Path $regPath -Name "DenyDeviceIDs" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $regPath -Name "DenyDeviceIDsRetroactive" -Value 0 -PropertyType DWord -Force | Out-Null

$i = 1
foreach ($id in $hwIds) {
    New-ItemProperty -Path $denyPath -Name "$i" -Value $id -PropertyType String -Force | Out-Null
    $i++
}

Write-Host "Blocked driver updates for: $($dev.FriendlyName)" -ForegroundColor Green
$hwIds


# enable drivers update
# Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "ExcludeWUDriversInQualityUpdate" -Value 0 -ErrorAction SilentlyContinue
# unlock intel ME
# Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeviceInstall\Restrictions" -Name "DenyDeviceIDs" -Value 0
