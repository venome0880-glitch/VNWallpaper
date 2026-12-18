#define AppName "VN Wallpaper"
#define AppVersion "0.1.4"
#define AppPublisher "VN Wallpaper"

[Setup]
AppId={{7C1E5D42-9B3A-4F0E-A6D1-2E8F5B4C9A31}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\Programs\VNWallpaper
DefaultGroupName=VN Wallpaper
DisableProgramGroupPage=yes
DisableWelcomePage=yes
DisableReadyMemo=yes
DisableDirPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=VNWallpaper-Setup
SetupIconFile=..\assets\brand\m7wall_app.ico
UninstallDisplayIcon={app}\m7wall-studio.exe
WizardStyle=modern
MinVersion=10.0.17763
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
CloseApplicationsFilter=*.exe
RestartApplications=no
SetupLogging=yes
Uninstallable=yes
VersionInfoDescription=VN Wallpaper Setup
VersionInfoProductName=VN Wallpaper
VersionInfoProductVersion={#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "startup"; Description: "Start VN Wallpaper automatically with Windows"; Flags: checkedonce

[Files]
Source: "..\dist\VNWallpaper-Release\m7wall-daemon.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\m7wall-studio.exe"; DestDir: "{app}"; Flags: ignoreversion
#ifdef IncludeDxc
Source: "..\dist\VNWallpaper-Release\tools\dxc\dxc.exe"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\dxcompiler.dll"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\LICENCE-MIT.txt"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\LICENSE-LLVM.txt"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\LICENSE-MS.txt"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\LICENSE.TXT"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\tools\dxc\ThirdPartyNotices.txt"; DestDir: "{app}\tools\dxc"; Flags: ignoreversion
#endif
Source: "..\dist\VNWallpaper-Release\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\shaders\examples\anime_multiverse.hlsl"; DestDir: "{app}\shaders\examples"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\shaders\examples\nebula_drift.hlsl"; DestDir: "{app}\shaders\examples"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\shaders\examples\synthwave_grid.hlsl"; DestDir: "{app}\shaders\examples"; Flags: ignoreversion
Source: "..\dist\VNWallpaper-Release\shaders\examples\*.spv"; DestDir: "{app}\shaders\examples"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\VN Wallpaper"; Filename: "{app}\m7wall-studio.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\VN Wallpaper"; Filename: "{app}\m7wall-studio.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\m7wall-daemon.exe"; Parameters: "--enable-startup"; Tasks: startup; Flags: runhidden waituntilterminated
Filename: "{app}\m7wall-daemon.exe"; WorkingDir: "{app}"; Flags: nowait skipifnotsilent
Filename: "{app}\m7wall-studio.exe"; Description: "Launch VN Wallpaper"; WorkingDir: "{app}"; Flags: postinstall nowait skipifsilent
Filename: "{app}\m7wall-studio.exe"; WorkingDir: "{app}"; Flags: nowait; Check: ShouldRelaunchStudio

[UninstallRun]
Filename: "{app}\m7wall-daemon.exe"; Parameters: "--exit"; RunOnceId: "StopVNWallpaperDaemon"; Flags: runhidden waituntilterminated
Filename: "{app}\m7wall-daemon.exe"; Parameters: "--disable-startup"; RunOnceId: "RemoveVNWallpaperStartup"; Flags: runhidden waituntilterminated

[Code]
function ShouldRelaunchStudio(): Boolean;
begin
  Result := ExpandConstant('{param:RELAUNCHSTUDIO|0}') = '1';
end;

const
  WM_CLOSE = $0010;

procedure StopVNWallpaperProcesses();
var
  DaemonPath: string;
  StudioHwnd: HWND;
  ResultCode: Integer;
  Attempts: Integer;
begin
  DaemonPath := ExpandConstant('{app}\m7wall-daemon.exe');
  if CheckForMutexes('Local\M7WallpaperDaemon') and FileExists(DaemonPath) then
    Exec(DaemonPath, '--exit', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  StudioHwnd := FindWindowByWindowName('VN Wallpaper');
  if StudioHwnd <> 0 then
    PostMessage(StudioHwnd, WM_CLOSE, 0, 0);

  Attempts := 0;
  while (Attempts < 10) and (CheckForMutexes('Local\M7WallpaperDaemon,Local\M7WallpaperStudio') or (FindWindowByWindowName('VN Wallpaper') <> 0)) do
  begin
    Sleep(500);
    Inc(Attempts);
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopVNWallpaperProcesses();
  Result := '';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
    StopVNWallpaperProcesses();
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    StopVNWallpaperProcesses();
end;
