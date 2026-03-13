unit Plugin.Bootstrap;

{ Convenience-Klasse für den kompletten App-Start.
  NICHT in der .dpk — Host-App bindet sie per uses ein.

  Typische .dpr:
    program MyApp;
    uses
      FMX.Forms,
      Plugin.Bootstrap,
      uMain in 'Source\uMain.pas';
    begin
      Application.Initialize;
      TPluginBootstrap.Run(
        TBootstrapConfig.Create('MyApp', ExtractFilePath(ParamStr(0))),
        TfrmMain);
      TPluginBootstrap.Shutdown;
    end.
}

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry, Plugin.Loader,
  Plugin.Logger, Plugin.EventBroker, Plugin.UI.Splash;

type
  TBootstrapConfig = record
    AppName: string;        // Für Logger-Pfad und Splash-Titel
    AppVersion: string;     // Splash-Anzeige (Default: '1.0.0')
    Copyright: string;      // Splash-Fusszeile (Default: '')
    BinPath: string;        // Pfad zu BPLs und plugins.json
    PluginsJson: string;    // Dateiname (Default: 'plugins.json')
    constructor Create(const AAppName, ABinPath: string;
      const APluginsJson: string = 'plugins.json');
  end;

  TPluginBootstrap = class
  private
    class var FLoader: TBPLLoader;
  public
    /// Vollständiger App-Start:
    ///   1. Splash anzeigen
    ///   2. Logger + EventBroker registrieren
    ///   3. BPLs laden (mit Splash-Fortschritt)
    ///   4. Alle Plugins initialisieren
    ///   5. Splash schliessen
    ///   6. MainForm erstellen + Application.Run
    ///
    /// BLOCKIERT bis die App geschlossen wird (Application.Run).
    /// Danach Shutdown aufrufen!
    class procedure Run(const AConfig: TBootstrapConfig;
      AMainFormClass: TComponentClass); static;

    /// Finalize Plugins + UnloadAll + ReleaseInstance
    /// Greift NICHT in die Zerstörung des MainForms ein.
    class procedure Shutdown; static;
  end;

implementation

{ TBootstrapConfig }

constructor TBootstrapConfig.Create(const AAppName, ABinPath: string;
  const APluginsJson: string);
begin
  AppName := AAppName;
  AppVersion := '1.0.0';
  Copyright := '';
  BinPath := ABinPath;
  PluginsJson := APluginsJson;
end;

{ TPluginBootstrap }

class procedure TPluginBootstrap.Run(const AConfig: TBootstrapConfig;
  AMainFormClass: TComponentClass);
var
  Splash: TPluginSplash;
  Svc: IInterface;
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  MainForm: TComponent;
  AppName, JsonFile: string;
begin
  // Defaults
  if AConfig.AppName <> '' then
    AppName := AConfig.AppName
  else
    AppName := 'App';

  if AConfig.PluginsJson <> '' then
    JsonFile := AConfig.PluginsJson
  else
    JsonFile := 'plugins.json';

  // 1. Splash anzeigen
  Splash := TPluginSplash.Create(nil);
  try
    Splash.SetAppInfo(AppName, AConfig.AppVersion);
    Splash.Show;
    Application.ProcessMessages;

    // 2. Core-Services registrieren (nur wenn nicht bereits vorhanden)
    if not TServiceRegistry.Instance.GetService(ILogger, Svc) then
      TServiceRegistry.Instance.RegisterService(ILogger,
        TFileLogger.Create(TPath.Combine(AConfig.BinPath, 'Logs')));

    if not TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
      TServiceRegistry.Instance.RegisterService(IEventBroker,
        TEventBroker.Create);

    // 3. Loader erstellen, Progress an Splash binden
    FLoader := TBPLLoader.Create(AConfig.BinPath);
    FLoader.OnProgress := Splash.UpdateProgress;

    // 4. Plugins laden
    FLoader.LoadAll(TPath.Combine(AConfig.BinPath, JsonFile));

    // 5. Alle Plugins initialisieren
    Plugins := TServiceRegistry.Instance.GetPlugins;
    for P in Plugins do
      P.Initialize;
  finally
    // 6. Splash schliessen und freigeben
    Splash.Free;
  end;

  // 7. MainForm erstellen + Application.Run
  Application.CreateForm(AMainFormClass, MainForm);
  Application.Run;
end;

class procedure TPluginBootstrap.Shutdown;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  // 1. Plugins finalisieren
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    try
      P.Finalize;
    except
    end;
  end;

  // 2. Lokale Interface-Referenzen lösen
  P := nil;
  Plugins := nil;

  // 3. MainForm freigeben (besitzt Kind-Frames aus BPLs)
  if Assigned(Application) and Assigned(Application.MainForm) then
    Application.MainForm.Free;

  // 4. Alle Interface-Referenzen in der Registry lösen
  //    WÄHREND BPLs noch geladen sind → _Release/Destroy mit gültigem VMT
  TServiceRegistry.Instance.ClearAll;

  // 5. BPLs entladen (Objekte bereits zerstört, finalization sicher)
  if Assigned(FLoader) then
  begin
    FLoader.UnloadAll;
    FreeAndNil(FLoader);
  end;

  // 6. Leere Registry zerstören
  TServiceRegistry.ReleaseInstance;
end;

end.
