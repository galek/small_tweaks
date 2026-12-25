Get-ItemProperty "Registry::HKEY_CLASSES_ROOT\AppID\{2ED83BAA-B2FD-43B1-99BF-E6149C622692}"
Get-ItemProperty "Registry::HKEY_CLASSES_ROOT\CLSID\{9EA82395-E31B-41CA-8DF7-EC1CEE7194DF}\LocalServer32" -ErrorAction SilentlyContinue
Get-ItemProperty "Registry::HKEY_CLASSES_ROOT\CLSID\{9EA82395-E31B-41CA-8DF7-EC1CEE7194DF}\InprocServer32" -ErrorAction SilentlyContinue


Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\TimeProviders\VMICTimeProvider" -Name "Enabled" -Value 0 -Type DWord -Force
Restart-Service W32Time -Force
