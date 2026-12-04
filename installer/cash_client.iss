; Cash Client - Windows installer (Inno Setup 6.5+)
;
; Build it with installer\build_installer.ps1, which runs `flutter build
; windows --release` with the company backend's address and public key
; (one installer for every credit union), copies the Visual C++ runtime
; next to the exe and then compiles this script with the version from
; pubspec.yaml. See README.md -> "Windows installer".
;
; Compiling this file directly (Inno Setup IDE / ISCC) also works once the
; release build and the runtime DLLs are in place. Paths are relative to this
; file, so it works from any clone.

#define MyAppName "Cash Client"
#define MyAppPublisher "Bynex Labs"
#define MyAppURL "https://bynexlabs.com"
#define MyAppExeName "cash_client_desktop.exe"

; Passed by build_installer.ps1 from pubspec.yaml (`version: 1.0.0+1` -> 1.0.0).
; The fallback is only for compiling by hand; keep it in step with pubspec.yaml.
#ifndef MyAppVersion
#define MyAppVersion "1.0.0"
#endif

#define RepoRoot AddBackslash(SourcePath) + ".."
#define BuildDir RepoRoot + "\build\windows\x64\runner\Release"

; build_installer.ps1 can pass -OutputDir; otherwise the setup goes to
; build\installer (git-ignored).
#ifndef OutputDir
#define OutputDir RepoRoot + "\build\installer"
#endif

#define DoubleAmp(Value) StringChange(Value, "&", "&&")

; ---- Fail early instead of producing a broken installer --------------------
#if !FileExists(BuildDir + "\" + MyAppExeName)
#error The release build is missing. Run installer\build_installer.ps1 -CompanyBackendUrl https://... -ConfigPublicKey ...
#endif
#if !FileExists(BuildDir + "\vcruntime140_1.dll")
#error The Visual C++ runtime DLLs are missing from the release folder. Run installer\build_installer.ps1 (it copies them from System32).
#endif

[Setup]
; AppId identifies Cash Client to Windows across versions: upgrades replace the
; installed copy because the id matches. NEVER change it.
AppId={{1FC066B0-B25B-4C66-AA27-71F91007664A}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppCopyright=Copyright (C) 2026 {#MyAppPublisher}

; File properties of the setup .exe itself.
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoProductName={#MyAppName}
VersionInfoDescription={#MyAppName} Setup

DefaultDirName={autopf}\{#MyAppName}
DisableProgramGroupPage=yes
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}

; The Flutter build is x64. Windows 11 on Arm runs it under emulation.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Flutter desktop supports 64-bit Windows 10 and later.
MinVersion=10.0

; Installs for all users (needs admin) by default. On a PC where the user
; isn't an administrator, Setup offers "Install for me only" instead
; ({autopf} then becomes the user's own Programs folder).
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog

; Upgrading while the app is open: Setup asks to close it first.
CloseApplications=yes
RestartApplications=no

OutputDir={#OutputDir}
OutputBaseFilename=CashClientSetup-{#MyAppVersion}
SetupIconFile={#RepoRoot}\windows\runner\resources\app_icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern windows11

; Code signing (removes the SmartScreen "unknown publisher" warning). Needs a
; code-signing certificate, then define a sign tool named "signtool" in the IDE
; (Tools -> Configure Sign Tools) and uncomment:
;SignTool=signtool
;SignedUninstaller=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; Remove the previous version's bundled Flutter assets before copying the new
; ones, so files dropped from a newer build don't linger. The user's settings
; are not here (they live in %APPDATA%), so nothing the user chose is touched.
Type: filesandordirs; Name: "{app}\data"

[Dirs]
; Which credit union this computer belongs to (its app ID and signed config,
; CASH_CLIENT_DESKTOP.md section 31) is kept once for the whole PC, so every
; Windows user can read and update it. Kept on uninstall: reinstalling and
; entering the same credit union's code gives a fresh config without Bynex
; Labs having to release the computer.
Name: "{commonappdata}\Bynex Labs\Cash Client"; Permissions: users-modify; Flags: uninsneveruninstall

[Files]
; Everything flutter build produced: cash_client_desktop.exe,
; flutter_windows.dll, plugin DLLs (printing, file selector, drag and drop,
; ...), the data\ folder with the app's assets and fonts, and the Visual C++
; runtime DLLs copied in by build_installer.ps1 (msvcp140.dll,
; vcruntime140.dll, vcruntime140_1.dll). Shipping those next to the exe means
; the app starts on PCs without the VC++ Redistributable.
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#DoubleAmp(MyAppName)}}"; Flags: nowait postinstall skipifsilent

; Uninstalling removes the program files only. The appearance settings in
; %APPDATA% (light/dark choice, sidebar state) and this computer's setup in
; %ProgramData%\Bynex Labs\Cash Client are kept, so a reinstall or upgrade
; keeps them. Sign-in tokens live in memory only and are never written to
; disk.
