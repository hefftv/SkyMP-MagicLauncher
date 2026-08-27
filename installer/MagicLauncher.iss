; SkyMP MagicLauncher — Inno Setup script (stub)
; Requires: Inno Setup 6.x (https://jrsoftware.org/isinfo.php)
; Build Release binaries first, then:
;   ISCC installer\MagicLauncher.iss
;
; Payload directory: installer\payload\  (stage cmake outputs here)

#define MyAppName "SkyMP MagicLauncher"
#define MyAppVersion "0.1.0"
#define MyAppPublisher "hefftv"
#define MyAppURL "https://github.com/hefftv/SkyMP-MagicLauncher"
#define MyAppExeName "magiclauncher.exe"

[Setup]
AppId={{A8F3C2E1-9D4B-4F70-9C1A-6E5B2D8F0A11}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
DefaultDirName={localappdata}\Programs\SkyMP-MagicLauncher
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
; Non-admin friendly
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\dist
OutputBaseFilename=SkyMP-MagicLauncher-Setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#MyAppExeName}
; SignTool=signtool when certificate available
; SetupIconFile=assets\icon.ico
LicenseFile=
InfoBeforeFile=

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Stage Release build into installer\payload before compiling this script.
Source: "payload\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Do not ship Skyrim, SKSE, or server modpacks in this installer.

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Only remove empty leftover dirs under {app}. User data lives in LauncherHome.
Type: filesandordirs; Name: "{app}"

[Code]
function InitializeUninstall(): Boolean;
begin
  Result := True;
  if MsgBox('Also delete MagicLauncher user data (profiles, content store, logs) under %LocalAppData%\SkyMP-MagicLauncher?'#13#10#13#10 +
            'Choose No to keep server profiles for a reinstall.',
            mbConfirmation, MB_YESNO) = IDYES then
  begin
    DelTree(ExpandConstant('{localappdata}\SkyMP-MagicLauncher'), True, True, True);
  end;
end;
