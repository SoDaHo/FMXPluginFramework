program SignedPluginsApp;

uses
  System.SysUtils, System.IOUtils, System.Classes,
  FMX.Forms, FMX.Dialogs,
  Plugin.Interfaces,
  Plugin.ServiceRegistry,
  Plugin.Loader,
  Plugin.Logger,
  Plugin.EventBroker,
  Plugin.Security,
  Plugin.UI.Splash in '..\..\Helpers\Plugin.UI.Splash.pas' {PluginSplash},
  uMain in 'Source\uMain.pas' {frmSecurityMain};

{$R *.res}

type
  TSignedPluginsApp = class
  private
    FLoader: TBPLLoader;
    function ValidateModule(const AFilePath: string): Boolean;
  public
    procedure Run;
    procedure Shutdown;
  end;

{ TSignedPluginsApp }

function TSignedPluginsApp.ValidateModule(const AFilePath: string): Boolean;
begin
  Result := TSecurityValidator.VerifyAuthenticode(AFilePath);
end;

procedure TSignedPluginsApp.Run;
var
  Splash: TPluginSplash;
  Svc: IInterface;
  BinPath, JsonFile: string;
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  BinPath := ExtractFilePath(ParamStr(0));
  JsonFile := TPath.Combine(BinPath, 'plugins.json');

  Splash := TPluginSplash.Create(nil);
  try
    Splash.SetAppInfo('SignedPlugins', '1.0.0');
    Splash.Show;
    Application.ProcessMessages;

    // Core-Services registrieren
    if not TServiceRegistry.Instance.GetService(ILogger, Svc) then
      TServiceRegistry.Instance.RegisterService(ILogger,
        TFileLogger.Create(TPath.Combine(BinPath, 'Logs')));

    if not TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
      TServiceRegistry.Instance.RegisterService(IEventBroker,
        TEventBroker.Create);

    // Loader mit Validierungs-Hook
    FLoader := TBPLLoader.Create(BinPath);
    FLoader.OnValidateModule := ValidateModule;
    FLoader.OnProgress := Splash.UpdateProgress;

    // Plugins laden — Exception bei required + ungültig
    FLoader.LoadAll(JsonFile);

    // Alle geladenen Plugins initialisieren
    Plugins := TServiceRegistry.Instance.GetPlugins;
    for P in Plugins do
      P.Initialize;
  finally
    Splash.Free;
  end;

  // MainForm erstellen + Application.Run
  Application.CreateForm(TfrmSecurityMain, frmSecurityMain);
  Application.Run;
end;

procedure TSignedPluginsApp.Shutdown;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    try
      P.Finalize;
    except
    end;
  end;

  if Assigned(Application) and Assigned(Application.MainForm) then
    Application.MainForm.Free;

  P := nil;
  Plugins := nil;

  TServiceRegistry.Instance.ClearAll;

  if Assigned(FLoader) then
  begin
    FLoader.UnloadAll;
    FreeAndNil(FLoader);
  end;

  TServiceRegistry.ReleaseInstance;
end;

var
  App: TSignedPluginsApp;
begin
  Application.Initialize;
  App := TSignedPluginsApp.Create;
  try
    try
      App.Run;
    except
      on E: Exception do
      begin
        ShowMessage('Plugin-Validierung fehlgeschlagen:' + sLineBreak +
          sLineBreak + E.Message);
      end;
    end;
  finally
    App.Shutdown;
    App.Free;
  end;
end.
