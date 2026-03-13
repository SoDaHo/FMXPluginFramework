program BasicApp;

uses
  System.SysUtils,
  FMX.Forms,
  Plugin.Bootstrap in '..\..\Helpers\Plugin.Bootstrap.pas',
  Plugin.UI.Splash in '..\..\Helpers\Plugin.UI.Splash.pas' {PluginSplash},
  Plugin.UI.MainForm in '..\..\Helpers\Plugin.UI.MainForm.pas' {PluginMainForm},
  Plugin.UI.Settings in '..\..\Helpers\Plugin.UI.Settings.pas' {PluginSettingsFrame: TFrame};

{$R *.res}

begin
  Application.Initialize;
  TPluginBootstrap.Run(
    TBootstrapConfig.Create('BasicApp', ExtractFilePath(ParamStr(0))),
    TPluginMainForm);
  TPluginBootstrap.Shutdown;
end.
