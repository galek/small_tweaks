# Находим активный беспроводной адаптер Intel
$adapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*Intel*Wi-Fi*" -or $_.InterfaceDescription -like "*Intel*Wireless*" }

if ($adapter) {
    $name = $adapter.Name
    Write-Host "Настраиваем адаптер: $name ($($adapter.InterfaceDescription))" -ForegroundColor Cyan

    # 1. Агрессивность роуминга -> Низшая (1)
    Set-NetAdapterAdvancedProperty -Name $name -RegistryKeyword "RoamingAggressiveness" -RegistryValue "1" -ErrorAction SilentlyContinue

    # 2. Предпочитаемый диапазон -> Предпочитать 5 ГГц (3) (чтобы не прыгал на 2.4 ГГц)
    Set-NetAdapterAdvancedProperty -Name $name -RegistryKeyword "PreferredBand" -RegistryValue "3" -ErrorAction SilentlyContinue

    # 3. MIMO энергосбережение -> Без SMPS (0)
    Set-NetAdapterAdvancedProperty -Name $name -RegistryKeyword "MIMOPowerSaveMode" -RegistryValue "0" -ErrorAction SilentlyContinue

    # 4. Отключаем U-APSD (энергосбережение пакетов, частая причина краша IntelIHVRouter10.dll)
    Set-NetAdapterAdvancedProperty -Name $name -RegistryKeyword "uAPSDSupport" -RegistryValue "0" -ErrorAction SilentlyContinue

    # 5. Запрещаем Windows отключать адаптер для экономии энергии
    Set-NetAdapterPowerManagement -Name $name -AllowComputerToTurnOffDevice Disabled -ErrorAction SilentlyContinue
    Disable-NetAdapterPowerManagement -Name $name -ErrorAction SilentlyContinue

    # Перезапускаем адаптер для применения параметров
    Restart-NetAdapter -Name $name
    Write-Host "Готово." -ForegroundColor Green
} else {
    Write-Host "Адаптер Intel Wi-Fi не найден." -ForegroundColor Red
}