# Находим все USB-концентраторы и устройства Bluetooth
$devices = Get-PnpDevice -PresentOnly | Where-Object { 
    $_.Class -eq "USB" -or $_.Class -eq "Bluetooth" -or $_.FriendlyName -like "*Hub*" 
}

foreach ($dev in $devices) {
    $instanceId = $dev.InstanceId
    $powerPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$instanceId\Device Parameters"
    
    # Отключаем Selective Suspend (выборочную приостановку USB) в реестре устройства
    if (Test-Path $powerPath) {
        Set-ItemProperty -Path $powerPath -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $powerPath -Name "AllowIdleIrpInD3" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# Отключаем через WMI управление питанием (аналог снятия галочки в Диспетчере устройств)
Get-CimInstance -ClassName MSPower_DeviceEnable -Namespace root\wmi -ErrorAction SilentlyContinue | 
    Where-Object { $_.InstanceName -like "*USB*" -or $_.InstanceName -like "*BTH*" } | 
    ForEach-Object {
        Set-CimInstance -InputObject $_ -Property @{ Enable = $false } -ErrorAction SilentlyContinue
    }

Write-Host "Энергосбережение для USB и Bluetooth отключено." -ForegroundColor Green
