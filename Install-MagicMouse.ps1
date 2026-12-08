#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName='Install')]
param(
    [Parameter(ParameterSetName='Install')]
    [ValidatePattern('^[A-Fa-f0-9]{64}$')][string]$ExpectedSHA256,
    [Parameter(ParameterSetName='Uninstall', Mandatory=$true)][switch]$Uninstall
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = $null
try {
    if ($env:OS -ne 'Windows_NT' -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { throw 'Windows x64 PowerShell is required.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if ($Uninstall) {
        if (-not $isAdmin) {
            Write-Host 'Approve the Windows UAC prompt to remove the driver.'
            $shell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $arguments = '-NoProfile -ExecutionPolicy RemoteSigned -File "' + $PSCommandPath + '" -Uninstall'
            $process = Start-Process -FilePath $shell -ArgumentList $arguments -Verb RunAs -Wait -PassThru
            if ($process.ExitCode -notin @(0,3010)) { throw "Uninstall failed: $($process.ExitCode)" }
            if ($process.ExitCode -eq 3010) { Write-Host 'Restart required.' }
            else { Write-Host 'Uninstall completed. Reconnect the mouse or restart if necessary.' }
            exit $process.ExitCode
        }
        $drivers = @(Get-WindowsDriver -Online | Where-Object {
            $_.OriginalFileName -and
            (Split-Path $_.OriginalFileName -Leaf) -eq 'AppleWirelessMouse.inf' -and
            $_.ProviderName -eq 'Apple Inc.' -and
            $_.Driver -match '^oem[0-9]+\.inf$'
        })
        if (-not $drivers.Count) { Write-Host 'No Apple Wireless Mouse driver found.'; exit 0 }
        $restart = $false
        foreach ($driver in $drivers) {
            Write-Host "Removing $($driver.Driver) (version $($driver.Version))..."
            & (Join-Path $env:SystemRoot 'System32\pnputil.exe') /delete-driver $driver.Driver /uninstall
            if ($LASTEXITCODE -eq 3010) { $restart = $true }
            elseif ($LASTEXITCODE -ne 0) { throw "PnPUtil removal failed: $LASTEXITCODE" }
        }
        if ($restart) { exit 3010 }
        Write-Host 'Apple Wireless Mouse driver packages removed.'
        exit 0
    }
    if ($isAdmin) { throw 'Start in a non-elevated PowerShell window.' }
    $id = 'BTHENUM\{00001124-0000-1000-8000-00805F9B34FB}_VID&0001004C_PID&0269'
    $mouse = @(Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId.StartsWith($id + '\', [StringComparison]::OrdinalIgnoreCase) })
    if (!$mouse.Count) { throw 'Pair a supported Magic Mouse over Bluetooth first (PID 0269).' }
    $zip = Join-Path $env:ProgramFiles '7-Zip\7z.exe'
    if (!(Test-Path -LiteralPath $zip -PathType Leaf)) { throw 'Install the latest 7-Zip from https://www.7-zip.org/ first.' }
    if ([version](Get-Item -LiteralPath $zip).VersionInfo.FileVersion -lt [version]'26.6') { throw 'Update 7-Zip to version 26.06 or newer.' }
    if ($PSVersionTable.PSEdition -eq 'Desktop') { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 }
    $root = Join-Path ([IO.Path]::GetTempPath()) ('MagicMouse-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $root | Out-Null
    $url = 'https://swcdn.apple.com/content/downloads/57/59/061-62383/5cwdopr0f0k6f3lqzb6j3ecnjx2ok9fdiw/BootCampESD.pkg'
    $pkg = Join-Path $root 'BootCampESD.pkg'
    Write-Host 'Downloading Apple Boot Camp package...'
    Invoke-WebRequest -Uri $url -UseBasicParsing -MaximumRedirection 0 -OutFile $pkg
    $hash = (Get-FileHash -LiteralPath $pkg -Algorithm SHA256).Hash
    Write-Host "Package SHA256: $hash"
    if ($ExpectedSHA256 -and $hash -ne $ExpectedSHA256) { throw 'Package hash mismatch.' }
    if (!$ExpectedSHA256) { Write-Warning 'No independently trusted package hash supplied. Windows will validate the signed driver package during installation.' }
    function Expand-Archive7z([string]$source,[string]$destination,[string]$mode) {
        if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing archive: $source" }
        New-Item -ItemType Directory -Path $destination | Out-Null
        & $zip $mode "-o$destination" '-y' '--' $source
        if ($LASTEXITCODE -ne 0) { throw "7-Zip failed: $LASTEXITCODE" }
    }
    $stage1 = Join-Path $root 'pkg'
    $stage2 = Join-Path $root 'payload'
    $stage3 = Join-Path $root 'dmg'
    Expand-Archive7z $pkg $stage1 'e'
    Expand-Archive7z (Join-Path $stage1 'Payload~') $stage2 'e'
    Expand-Archive7z (Join-Path $stage2 'WindowsSupport.dmg') $stage3 'x'
    $driver = Join-Path $stage3 'BootCamp\Drivers\Apple\AppleWirelessMouse'
    $inf = Join-Path $driver 'AppleWirelessMouse.inf'
    $cat = Join-Path $driver 'AppleWirelessMouse.cat'
    $sys = Join-Path $driver 'AppleWirelessMouse.sys'
    foreach ($file in @($inf,$cat,$sys)) { if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing driver file: $file" } }
    $sig = Get-AuthenticodeSignature -FilePath $cat
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch '^CN=Microsoft Windows Hardware Compatibility Publisher, O=Microsoft Corporation,') { throw 'Unexpected or invalid catalog signature.' }
    if (!(Select-String -LiteralPath $inf -SimpleMatch $id -Quiet)) { throw 'Driver hardware ID mismatch.' }
    Write-Host 'Catalog signature and hardware ID verified.'
    Write-Warning 'Driver version 6.1.7700.0 dates from 2019. Known vulnerabilities have not been independently assessed.'
    Write-Host 'Approve the Windows UAC prompt to install the driver.'
    $process = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\pnputil.exe') -ArgumentList ('/add-driver "' + $inf + '" /install') -Verb RunAs -Wait -PassThru
    if ($process.ExitCode -notin @(0,3010)) { throw "PnPUtil failed: $($process.ExitCode)" }
    $bound = @(Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DeviceID -in $mouse.InstanceId -and $_.DriverVersion -eq '6.1.7700.0' -and $_.DriverProviderName -match 'Apple' })
    if ($bound.Count) { Write-Host 'Apple driver detected on the device. Test scrolling.' -ForegroundColor Green; $bound | Select-Object DeviceName,InfName,DriverVersion | Format-Table }
    else { Write-Warning 'Driver binding not confirmed. Reconnect the mouse or restart Windows and check Device Manager.' }
    if ($process.ExitCode -eq 3010) { Write-Host 'Restart required.' }
} catch { Write-Error $_ -ErrorAction Continue; exit 1 }
finally { if ($root -and (Test-Path -LiteralPath $root)) { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue } }
