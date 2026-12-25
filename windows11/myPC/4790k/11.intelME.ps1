$workDir = "$env:TEMP\Intel_MEI_11.7.0.1069"
$cabFile = "$workDir\mei_11.7.0.1069.cab"
Remove-Item -Path $workDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -Path $workDir -ItemType Directory -Force | Out-Null

# 1. Remove old Intel MEI drivers from Driver Store
Write-Host "Checking and removing old Intel MEI drivers..." -ForegroundColor Cyan
$oldDrivers = Get-WindowsDriver -Online | Where-Object { 
    $_.OriginalFileName -like "*heci.inf*" -or ($_.ProviderName -eq "Intel" -and $_.ClassName -eq "System" -and $_.Version -like "11.7.*")
}

foreach ($drv in $oldDrivers) {
    Write-Host "Removing: $($drv.Driver) (Version: $($drv.Version))" -ForegroundColor Yellow
    pnputil /delete-driver $drv.Driver /uninstall /force | Out-Null
}

# 2. Fetch fresh download URL from Microsoft Update Catalog API for Intel MEI 11.7.0.1069
# Update IDs for Intel - System - 11.7.0.1069 (x64):
$updateIds = @(
    "8e89e4b9-6848-413b-9904-135629a5b739",
    "c7f67725-6806-44b3-832d-38d1c27a3f57",
    "313c0c40-264d-4908-8c28-140417f70b88"
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[System.Net.ServicePointManager]::ServerCertificateValidationCallback = { $true }

$downloaded = $false
foreach ($uid in $updateIds) {
    if ($downloaded) { break }
    Write-Host "Requesting direct link for UpdateID: $uid..." -ForegroundColor Cyan
    try {
        $postData = "updateIDs=[{`"size`":0,`"languages`":`"`",`"uidInfo`":`"$uid`",`"updateID`":`"$uid`"}]"
        $resp = Invoke-WebRequest -Uri "https://microsoft.com" `
            -Method Post `
            -Body $postData `
            -ContentType "application/x-www-form-urlencoded" `
            -UserAgent "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" `
            -UseBasicParsing -ErrorAction Stop

        if ($resp.Content -match "https?://[^\s'""]+\.cab") {
            $cabUrl = $matches[0]
            $uriObj = [System.Uri]$cabUrl
            $cdnHost = $uriObj.Host
            $cdnPath = $uriObj.PathAndQuery

            Write-Host "Found URL: $cabUrl" -ForegroundColor DarkCyan
            $dnsRecord = Resolve-DnsName -Name $cdnHost -Server "1.1.1.1" -Type A -ErrorAction Stop | Where-Object { $_.IPAddress } | Select-Object -First 1
            $ip = $dnsRecord.IPAddress

            Write-Host "Downloading via $ip ($cdnHost)..." -ForegroundColor Cyan
            $wc = New-Object System.Net.WebClient
            $wc.Headers.Add("Host", $cdnHost)
            $wc.DownloadFile("https://$ip$cdnPath", $cabFile)

            if ((Test-Path $cabFile) -and ((Get-Item $cabFile).Length -gt 10000)) {
                $downloaded = $true
            }
        }
    } catch {
        Write-Host "Attempt for $uid failed: $($_.Exception.Message)" -ForegroundColor DarkYellow
    }
}

if ($downloaded) {
    Write-Host "Extracting driver files..." -ForegroundColor Cyan
    expand.exe -F:* $cabFile $workDir | Out-Null
    
    $infFile = Get-ChildItem -Path $workDir -Filter "*.inf" -Recurse | Select-Object -First 1
    if ($infFile) {
        Write-Host "Installing $($infFile.FullName)..." -ForegroundColor Cyan
        pnputil /add-driver $infFile.FullName /install
        Write-Host "Intel MEI 11.7.0.1069 installed successfully. Reboot required." -ForegroundColor Green
    } else {
        Write-Host "INF file not found in extracted archive." -ForegroundColor Red
    }
} else {
    Write-Host "Could not retrieve CAB from Microsoft Update Catalog (blocked or IDs expired)." -ForegroundColor Red
}

# 3. Clean up residual Intel ME background services if present
$services = @("LMS", "jhi_service", "Intel(R) Capability Licensing Service Interface")
foreach ($svc in $services) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "Disabled residual service: $svc" -ForegroundColor DarkGray
    }
}
