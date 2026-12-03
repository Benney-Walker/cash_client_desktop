# Builds the Cash Client Windows installer.
#
# 1. reads the version from pubspec.yaml
# 2. runs `flutter build windows --release` with the server address
#    (--dart-define=API_BASE_URL=...), which is fixed in the build
# 3. copies the Visual C++ runtime DLLs next to cash_client_desktop.exe
# 4. compiles installer\cash_client.iss with Inno Setup (ISCC.exe)
#
# Run from anywhere (PowerShell):
#   powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -ApiBaseUrl "https://api.example.com"
# Options:
#   -ApiBaseUrl "https://..."                                  the backend this build talks to (required unless -SkipFlutterBuild)
#   -CreditUnionName "Penco Credit Union"                      heading printed on receipts (default "Cash Client")
#   -MapTileUrl "https://..." -MapAttribution "..."            a keyed map tile provider (default OpenStreetMap)
#   -AllowHttp                                                 accept an http:// address (test builds only)
#   -OutputDir "D:\path\to\Setups"                             where the setup goes (default build\installer)
#   -Iscc "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"       if Inno Setup isn't found automatically
#   -SkipFlutterBuild                                          reuse the existing release build

param(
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
if (-not $SkipFlutterBuild) {
    # The server address is fixed in the build and can't be changed in the
    # app (CASH_CLIENT_DESKTOP.md section 13), so a build without it is useless.
    if (-not $ApiBaseUrl) {
        throw 'Pass the server address: -ApiBaseUrl "https://..." (it is fixed in the build).'
    }
    $ApiBaseUrl = $ApiBaseUrl.Trim().TrimEnd('/')
    if (-not ($ApiBaseUrl -match '^https?://[^/\s]+')) {
        throw "-ApiBaseUrl must be a full address such as https://api.example.com (got '$ApiBaseUrl')."
    }
    if ($ApiBaseUrl -like 'http://*' -and -not $AllowHttp) {
        throw 'Release builds must use an https:// address: passwords and money go over this connection. For a test build on a local network, add -AllowHttp.'
    }
    Write-Host "Server: $ApiBaseUrl"

    $defines = @("--dart-define=API_BASE_URL=$ApiBaseUrl")
    if ($CreditUnionName) { $defines += "--dart-define=CREDIT_UNION_NAME=$CreditUnionName" }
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
