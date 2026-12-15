; Inno Setup script. Built by .github/workflows/release.yml:
;   iscc /DAppVersion=1.2.3 /DSourceDir=<release dir> /DOutputDir=<out> installer.iss
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif

[Setup]
AppId={{6C2B7E4A-3F1D-4B8E-9C55-2E7A9D41F0B3}
AppName=Kitty 表單管理
AppVersion={#AppVersion}
AppPublisher=kittyrole
DefaultDirName={autopf}\KittyFormManagement
DefaultGroupName=Kitty 表單管理
OutputDir={#OutputDir}
OutputBaseFilename=kitty-form-management-{#AppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequiredOverridesAllowed=dialog
UninstallDisplayIcon={app}\kitty_form_management.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Kitty 表單管理"; Filename: "{app}\kitty_form_management.exe"
Name: "{autodesktop}\Kitty 表單管理"; Filename: "{app}\kitty_form_management.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\kitty_form_management.exe"; Description: "{cm:LaunchProgram,Kitty 表單管理}"; Flags: nowait postinstall skipifsilent
