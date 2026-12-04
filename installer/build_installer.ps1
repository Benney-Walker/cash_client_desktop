# Builds the Cash Client Windows installer.
#
# 1. reads the version from pubspec.yaml
# 2. runs `flutter build windows --release` with the company backend's
#    address and public key, so one installer serves every credit union:
#    each computer gets its credit union's backend at first-run setup
#    (CASH_CLIENT_DESKTOP.md section 31)
# 3. copies the Visual C++ runtime DLLs next to cash_client_desktop.exe
# 4. compiles installer\cash_client.iss with Inno Setup (ISCC.exe)
#
# Run from anywhere (PowerShell):
#   powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -CompanyBackendUrl "https://..." -ConfigPublicKey "Gb9E...="
# Options:
#   -CompanyBackendUrl "https://..."                           the company (Bynex Labs) backend (required)
#   -ConfigPublicKey "Gb9E...="                                the company's Ed25519 public key, publicKeyRawBase64 (required)
#   -ConfigKeyId "bynex-config-1"                              the key's id (default bynex-config-1)
#   -MapTileUrl "https://..." -MapAttribution "..."            a keyed map tile provider (default OpenStreetMap)
#   -AllowHttp                                                 accept http:// addresses (test builds only)
#   -OutputDir "D:\path\to\Setups"                             where the setup goes (default build\installer)
#   -Iscc "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"       if Inno Setup isn't found automatically
#   -SkipFlutterBuild                                          reuse the existing release build
# Developer builds only (skip setup and talk to one credit union's backend):
#   -ApiBaseUrl "http://192.168.1.10:8080" -CreditUnionName "Test Credit Union" -AllowHttp

param(
    [string]$CompanyBackendUrl,
    [string]$ConfigPublicKey,
    [string]$ConfigKeyId,
    [string]$ApiBaseUrl,
    [string]$CreditUnionName,
    [string]$MapTileUrl,
    [string]$MapAttribution,
    [switch]$AllowHttp,
    [string]$OutputDir,
    [string]$Iscc,
    [switch]$SkipFlutterBuild
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# ---- 1. Version from pubspec.yaml ------------------------------------------
$match = Select-String -Path (Join-Path $root 'pubspec.yaml') -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)' | Select-Object -First 1
if (-not $match) { throw 'No "version: x.y.z" line found in pubspec.yaml.' }
$version = $match.Matches[0].Groups[1].Value
Write-Host "Cash Client $version"

# ---- 2. Release build --------------------------------------------------------
# Checks an address and returns it without a trailing slash.
function Test-Address([string]$Name, [string]$Value) {
    $Value = $Value.Trim().TrimEnd('/')
    if (-not ($Value -match '^https?://[^/\s]+')) {
        throw "-$Name must be a full address such as https://api.example.com (got '$Value')."
    }
    if ($Value -like 'http://*' -and -not $AllowHttp) {
        throw "-$Name must use https://: passwords and money go over this connection. For a test build on a local network, add -AllowHttp."
    }
    return $Value
}

if (-not $SkipFlutterBuild) {
    $defines = @()
    if ($ApiBaseUrl) {
        # A developer build: no setup, always this one credit union backend.
        $ApiBaseUrl = Test-Address 'ApiBaseUrl' $ApiBaseUrl
        Write-Warning "Developer build: it skips setup and always uses $ApiBaseUrl. Don't give it to a credit union."
        $defines += "--dart-define=API_BASE_URL=$ApiBaseUrl"
        if ($CreditUnionName) { $defines += "--dart-define=CREDIT_UNION_NAME=$CreditUnionName" }
    }
    else {
        if (-not $CompanyBackendUrl) {
            throw 'Pass the company backend: -CompanyBackendUrl "https://..." (each computer gets its credit union from it at setup).'
        }
        if (-not $ConfigPublicKey) {
            throw 'Pass the company public key: -ConfigPublicKey "<publicKeyRawBase64>" (setup refuses configs it cannot check).'
        }
        $CompanyBackendUrl = Test-Address 'CompanyBackendUrl' $CompanyBackendUrl
        try { $keyBytes = [Convert]::FromBase64String($ConfigPublicKey.Trim()) }
        catch { throw '-ConfigPublicKey is not base64. Use publicKeyRawBase64 from the company backend.' }
        if ($keyBytes.Length -ne 32) {
            throw "-ConfigPublicKey must be the 32-byte raw Ed25519 key (publicKeyRawBase64), not the X.509 form (got $($keyBytes.Length) bytes)."
        }
        Write-Host "Company backend: $CompanyBackendUrl"
        $defines += "--dart-define=COMPANY_BACKEND_URL=$CompanyBackendUrl"
        $defines += "--dart-define=CONFIG_PUBLIC_KEY=$($ConfigPublicKey.Trim())"
        if ($ConfigKeyId) { $defines += "--dart-define=CONFIG_KEY_ID=$ConfigKeyId" }
    }
    if ($MapTileUrl) { $defines += "--dart-define=MAP_TILE_URL=$MapTileUrl" }
    if ($MapAttribution) { $defines += "--dart-define=MAP_ATTRIBUTION=$MapAttribution" }

    flutter build windows --release @defines
    if ($LASTEXITCODE -ne 0) { throw 'flutter build windows --release failed.' }
}
$release = Join-Path $root 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $release 'cash_client_desktop.exe'))) {
    throw "cash_client_desktop.exe not found in $release."
}

# ---- 3. Visual C++ runtime ---------------------------------------------------
# A 32-bit PowerShell sees SysWOW64 (32-bit DLLs) as System32; Sysnative
# reaches the real 64-bit folder.
$system = if ([Environment]::Is64BitProcess) { Join-Path $env:WINDIR 'System32' } else { Join-Path $env:WINDIR 'Sysnative' }
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    $source = Join-Path $system $dll
    if (-not (Test-Path $source)) {
        throw "$dll not found in $system. Install the Visual C++ Redistributable (x64) on this PC and run again."
    }
    Copy-Item $source $release -Force
}
Write-Host 'Copied the Visual C++ runtime into the release folder.'

# ---- 4. Inno Setup -----------------------------------------------------------
if (-not $Iscc) {
    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 7\ISCC.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:ProgramFiles 'Inno Setup 7\ISCC.exe'),
        (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 7\ISCC.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe')
    )
    $Iscc = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $Iscc) {
        $command = Get-Command iscc -ErrorAction SilentlyContinue
        if ($command) { $Iscc = $command.Source }
    }
    if (-not $Iscc) { throw 'ISCC.exe (Inno Setup) not found. Install Inno Setup or pass -Iscc <path>.' }
}

$arguments = @("/DMyAppVersion=$version")
if ($OutputDir) { $arguments += "/DOutputDir=$OutputDir" }
$arguments += (Join-Path $PSScriptRoot 'cash_client.iss')

& $Iscc @arguments
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup failed to compile the installer.' }

$target = if ($OutputDir) { $OutputDir } else { Join-Path $root 'build\installer' }
Write-Host "Installer: $(Join-Path $target "CashClientSetup-$version.exe")"
