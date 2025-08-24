[Setup]
AppName=TerraCrypt Email
AppVersion=1.0.0
DefaultDirName={pf}\TerraCryptEmail
DefaultGroupName=TerraCrypt Email
OutputBaseFilename=TerraCryptEmailInstaller
Compression=lzma
SolidCompression=yes

[Files]
Source: "C:\Users\User\Desktop\TerraCryptEmail-Flutter\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs

[Icons]
Name: "{group}\TerraCrypt Email"; Filename: "{app}\terra_crypt_email.exe"
Name: "{commondesktop}\TerraCrypt Email"; Filename: "{app}\terra_crypt_email.exe"

[Run]
Filename: "{app}\terra_crypt_email.exe"; Description: "Launch TerraCrypt Email"; Flags: nowait postinstall skipifsilent
