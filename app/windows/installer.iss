; Inno Setup script for the Windows setup program. The Build and Deploy
; workflows pass BundleDir, the folder holding the built app, and Version.

[Setup]
; Identifies the installed app to later versions, so never change it.
AppId=app.thomasclark.spoiltsupper
AppName=Spoilt Supper
AppPublisher=Thomas Clark
AppVersion={#Version}
VersionInfoVersion={#Version}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DefaultDirName={autopf}\Spoilt Supper
DisableProgramGroupPage=yes
; Install for the current user by default, but offer all users.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
UninstallDisplayIcon={app}\spoilt_supper.exe
UninstallDisplayName=Spoilt Supper

[Files]
Source: "{#BundleDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{autoprograms}\Spoilt Supper"; Filename: "{app}\spoilt_supper.exe"
