$regPath = "HKLM:\SOFTWARE\Microsoft\WindowsRuntime\ActivatableClassId\Windows.Gaming.GameBar.PresenceServer.Internal.PresenceWriter"

# Enable SeTakeOwnershipPrivilege
$code = @"
using System;
using System.Runtime.InteropServices;
public class TokenManipulator {
    [DllImport("advapi32.dll", ExactSpelling = true, SetLastError = true)]
    internal static extern bool AdjustTokenPrivileges(IntPtr htok, bool disall, ref TokPriv1Luid newst, int len, IntPtr prev, IntPtr relen);
    [DllImport("kernel32.dll", ExactSpelling = true)]
    internal static extern IntPtr GetCurrentProcess();
    [DllImport("advapi32.dll", ExactSpelling = true, SetLastError = true)]
    internal static extern bool OpenProcessToken(IntPtr h, int acc, ref IntPtr phtok);
    [DllImport("advapi32.dll", SetLastError = true)]
    internal static extern bool LookupPrivilegeValue(string host, string name, ref long pluid);
    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    internal struct TokPriv1Luid { public int Count; public long Luid; public int Attr; }
    public static void EnablePrivilege(string privilege) {
        IntPtr htok = IntPtr.Zero;
        OpenProcessToken(GetCurrentProcess(), 0x28, ref htok);
        TokPriv1Luid tp = new TokPriv1Luid { Count = 1, Attr = 0x2 };
        LookupPrivilegeValue(null, privilege, ref tp.Luid);
        AdjustTokenPrivileges(htok, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
    }
}
"@
Add-Type -TypeDefinition $code
[TokenManipulator]::EnablePrivilege("SeTakeOwnershipPrivilege")

$adminSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-32-544")
$adminRule = New-Object System.Security.AccessControl.RegistryAccessRule(
    $adminSid,
    [System.Security.AccessControl.RegistryRights]::FullControl,
    [System.Security.AccessControl.InheritanceFlags]::ContainerInherit,
    [System.Security.AccessControl.PropagationFlags]::None,
    [System.Security.AccessControl.AccessControlType]::Allow
)

$subPath = "SOFTWARE\Microsoft\WindowsRuntime\ActivatableClassId\Windows.Gaming.GameBar.PresenceServer.Internal.PresenceWriter"
$key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey(
    $subPath,
    [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
    [System.Security.AccessControl.RegistryRights]::TakeOwnership
)

if ($key) {
    $acl = $key.GetAccessControl()
    $acl.SetOwner($adminSid)
    $key.SetAccessControl($acl)
    $key.Close()

    $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey(
        $subPath,
        [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
        [System.Security.AccessControl.RegistryRights]::ChangePermissions
    )
    $acl = $key.GetAccessControl()
    $acl.AddAccessRule($adminRule)
    $key.SetAccessControl($acl)
    $key.Close()

    # Set ActivationType to 0 (In-Process) instead of 1 (Out-of-Process) to prevent DCOM 30s timeout
    Set-ItemProperty -Path $regPath -Name "ActivationType" -Value 0 -Type DWord -Force
    Write-Host "PresenceWriter ActivationType set to 0. DCOM 10010 timeout fixed." -ForegroundColor Green
} else {
    Write-Host "Registry key not found." -ForegroundColor Yellow
}
