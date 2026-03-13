program MyApp;

uses
  System.SysUtils,
  FMX.Forms,
  uStartup in 'Source\uStartup.pas',
  uSplash in 'Source\uSplash.pas' {AppSplash},
  uMain in 'Source\uMain.pas' {frmMain};

{$R *.res}

begin
  Application.Initialize;
  TAppStartup.Run;
  TAppStartup.Shutdown;
end.
