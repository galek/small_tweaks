Stop-Service -Name "SamsungMagicianSVC" -Force -ErrorAction SilentlyContinue
Set-Service -Name "SamsungMagicianSVC" -StartupType Manual
