program HashValidationApp;

uses
  System.SysUtils, System.IOUtils, System.Classes,
  FMX.Forms, FMX.Dialogs,
  Plugin.Interfaces,
  Plugin.ServiceRegistry,
  Plugin.Loader,
  Plugin.Logger,
  Plugin.EventBroker,
  Plugin.Manifest,
  Plugin.UI.Splash in '..\..\Helpers\Plugin.UI.Splash.pas' {PluginSplash},
  uMain in 'Source\uMain.pas' {frmHashMain};

{$R *.res}

type
  THashValidationApp = class
  private
    FLoader: TBPLLoader;
    FManifest: TManifestValidator;
  public
    procedure Run;
    procedure Shutdown;
  end;

{ THashValidationApp }

procedure THashValidationApp.Run;
var
  Splash: TPluginSplash;
  Svc: IInterface;
  BinPath, JsonFile: string;
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  BinPath := ExtractFilePath(ParamStr(0));
  JsonFile := TPath.Combine(BinPath, 'plugins.json');

  // Manifest-Validator erstellen (liest sha256-Felder aus plugins.json)
  FManifest := TManifestValidator.Create(JsonFile);

  Splash := TPluginSplash.Create(nil);
  try
    Splash.SetAppInfo('HashValidation', '1.0.0');
    Splash.Show;
    Application.ProcessMessages;

    // Core-Services registrieren
    if not TServiceRegistry.Instance.GetService(ILogger, Svc) then
      TServiceRegistry.Instance.RegisterService(ILogger,
        TFileLogger.Create(TPath.Combine(BinPath, 'Logs')));

    if not TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
      TServiceRegistry.Instance.RegisterService(IEventBroker,
        TEventBroker.Create);

    // Loader mit Hash-Validierungs-Hook
    FLoader := TBPLLoader.Create(BinPath);
    FLoader.OnValidateModule := FManifest.ValidateModule;
    FLoader.OnProgress := Splash.UpdateProgress;

    // Plugins laden -- Exception bei required + ungültigem Hash
    FLoader.LoadAll(JsonFile);

    // Alle geladenen Plugins initialisieren
    Plugins := TServiceRegistry.Instance.GetPlugins;
    for P in Plugins do
      P.Initialize;
  finally
    Splash.Free;
  end;

  // MainForm erstellen + Application.Run
  Application.CreateForm(TfrmHashMain, frmHashMain);
  Application.Run;
end;

procedure THashValidationApp.Shutdown;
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
  FreeAndNil(FManifest);
end;

var
  App: THashValidationApp;
begin
  Application.Initialize;
  App := THashValidationApp.Create;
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
