# 1. Разрешаем выполнение скриптов в текущей сессии и ставим модуль управления обновлениями
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force
Install-Module -Name PSWindowsUpdate -Force -Confirm:$false

# 2. Ищем и устанавливаем обновление до 26H2 (без автоматической перезагрузки)
Get-WindowsUpdate -Category "Upgrades" -Title "*26H2*" -AcceptAll -Install -IgnoreReboot
