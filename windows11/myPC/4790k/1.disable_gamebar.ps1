# 1. Оставляем GameConfigStore активным, чтобы Windows определяла игры для Auto HDR
New-Item -Path "HKCU:\System\GameConfigStore" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 1 -Type DWord -Force

# 2. Отключаем только фоновую запись клипов (которая дергает Game Bar)
New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force

# 3. Мгновенно завершаем вызов PresenceWriter без 30-секундного таймаута DCOM
$ifeo = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\PresenceWriter.exe"
New-Item -Path $ifeo -Force | Out-Null
Set-ItemProperty -Path $ifeo -Name "Debugger" -Value "systray.exe" -Type String -Force
