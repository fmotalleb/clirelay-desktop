#ifndef Target
#define Target "x64"
#endif
#if Target == "arm64"
#define Arch "arm64"
#define Allowed "arm64"
#else
#define Arch "amd64"
#define Allowed "x64compatible"
#endif
#define Bundle "..\..\build\windows\" + Target + "\runner\Release"
#define Exe "clirelay_companion.exe"
[Setup]
AppId=dev.fmotalleb.clirelay_companion
AppName=CLIRelay Companion
AppVersion={#GetVersionNumbersString(Bundle + "\" + Exe)}
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\CLIRelay Companion
ArchitecturesAllowed={#Allowed}
OutputDir=..\..\build\packages
OutputBaseFilename=clirelay-companion-windows-{#Arch}
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#Exe}
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
[Files]
Source: "{#Bundle}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
[Icons]
Name: "{userprograms}\CLIRelay Companion"; Filename: "{app}\{#Exe}"
[Run]
Filename: "{app}\{#Exe}"; Description: "Launch CLIRelay Companion"; Flags: nowait postinstall skipifsilent
