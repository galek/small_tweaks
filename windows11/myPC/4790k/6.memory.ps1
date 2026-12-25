# 1. Disable Memory Compression and Page Combining (Windows 7 style)
Disable-MMAgent -MemoryCompression -PageCombining -ErrorAction SilentlyContinue

# 2. Disable SysMain (Superfetch) service
Stop-Service -Name "SysMain" -Force -ErrorAction SilentlyContinue
Set-Service -Name "SysMain" -StartupType Disabled -ErrorAction SilentlyContinue

$memPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"

# 3. Keep kernel and drivers in physical RAM (disable paging executive)
Set-ItemProperty -Path $memPath -Name "DisablePagingExecutive" -Value 1 -Type DWord -Force

# 4. Disable ReadyBoot and Windows Resource Exhaustion Detector (aggressive OOM killer)
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" -Name "Start" -Value 0 -Type DWord -ErrorAction SilentlyContinue
$radPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ResourceExhaustionDetector"
if (Test-Path $radPath) {
    Set-ItemProperty -Path $radPath -Name "Enabled" -Value 0 -Type DWord -Force
}

# 5. Set fixed 8192 MB (8 GB) pagefile on C: directly via registry
Set-ItemProperty -Path $memPath -Name "PagingFiles" -Value @("C:\pagefile.sys 8192 8192") -Type MultiString -Force
Remove-ItemProperty -Path $memPath -Name "ExistingPageFiles" -ErrorAction SilentlyContinue

Write-Host "Memory settings applied (Windows 7 mode + 8 GB fixed pagefile). Reboot required." -ForegroundColor Green
