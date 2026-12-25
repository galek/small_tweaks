# 1. Находим установленный OEM-пакет драйвера Logitech C910 и удаляем его из хранилища драйверов
$camDrivers = Get-WindowsDriver -Online | Where-Object { 
    $_.ProviderName -like "*Logitech*" -and ($_.ClassName -eq "Image" -or $_.ClassName -eq "Camera" -or $_.OriginalFileName -like "*lvuvc*") 
}

foreach ($drv in $camDrivers) {
    Write-Host "Удаляем старый пакет драйвера: $($drv.Driver) ($($drv.OriginalFileName))" -ForegroundColor Yellow
    pnputil /delete-driver $drv.Driver /uninstall /force
}

# 2. Перезапускаем поиск оборудования, чтобы Windows 11 подхватила камеру стандартным драйвером usbvideo.sys
pnputil /scan-devices
Write-Host "Готово. Камера переведена на системный драйвер USB Video Device." -ForegroundColor Green
