# 1. See why camsvc failed to start
sc.exe start camsvc
sc.exe qc camsvc

# 2. Check current network profile name (should now be G75!)
Get-NetConnectionProfile | Format-Table Name, InterfaceAlias, NetworkCategory, IPv4Connectivity -AutoSize

# 3. Check if SystemSettings / ShellExperienceHost are blocked by AppX/DCOM permissions
Get-AppxPackage -Name "*ShellExperienceHost*", "*immersivecontrolpanel*" | Format-Table Name, Status, PackageFullName -AutoSize
