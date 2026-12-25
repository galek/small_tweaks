$clsid = "{9EA82395-E31B-41CA-8DF7-EC1CEE7194DF}"
$appid = "{2ED83BAA-B2FD-43B1-99BF-E6149C622692}"

# Enable SeTakeOwnershipPrivilege in current PowerShell process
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

# Take ownership and grant FullControl to Administrators on CLSID and AppID
$regPaths = @("CLSID\$clsid", "AppID\$appid")
foreach ($subPath in $regPaths) {
    $key = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey(
        $subPath,
        [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
        [System.Security.AccessControl.RegistryRights]::TakeOwnership
    )
    if ($key) {
        $acl = $key.GetAccessControl()
        $acl.SetOwner($adminSid)
        $key.SetAccessControl($acl)
        $key.Close()

        $key = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey(
            $subPath,
            [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree,
            [System.Security.AccessControl.RegistryRights]::ChangePermissions
        )
        $acl = $key.GetAccessControl()
        $acl.AddAccessRule($adminRule)
        $key.SetAccessControl($acl)
        $key.Close()
    }
}

# Modify LaunchPermission on AppID to allow Local Activation (bit 0x8) for NETWORK SERVICE (S-1-5-20)
$appKey = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey("AppID\$appid", $true)
if ($appKey) {
    $rawSd = $appKey.GetValue("LaunchPermission")
    if (-not $rawSd) {
        # Fallback to DefaultLaunchPermission if specific LaunchPermission is absent
        $oleKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SOFTWARE\Microsoft\Ole", $false)
        $rawSd = $oleKey.GetValue("DefaultLaunchPermission")
        $oleKey.Close()
    }

    if ($rawSd) {
        $sd = New-Object System.Security.AccessControl.RawSecurityDescriptor($rawSd, 0)
        $netSvcSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-20")
        # COM_RIGHTS_EXECUTE (1) | COM_RIGHTS_EXECUTE_LOCAL (2) | COM_RIGHTS_ACTIVATE_LOCAL (8) = 11 (0xB)
        $ace = New-Object System.Security.AccessControl.CommonAce(
            [System.Security.AccessControl.AceFlags]::None,
            [System.Security.AccessControl.AceQualifier]::AccessAllowed,
            11,
            $netSvcSid,
            $false,
            $null
        )
        $sd.DiscretionaryAcl.InsertAce($sd.DiscretionaryAcl.Count, $ace)
        $newSdBytes = New-Object byte[] ($sd.BinaryLength)
        $sd.GetBinaryForm($newSdBytes, 0)
        $appKey.SetValue("LaunchPermission", $newSdBytes, [Microsoft.Win32.RegistryValueKind]::Binary)
        Write-Host "DCOM LaunchPermission updated for NETWORK SERVICE." -ForegroundColor Green
    }
    $appKey.Close()
}
