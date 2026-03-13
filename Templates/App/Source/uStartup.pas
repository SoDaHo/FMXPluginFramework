unit uStartup;

{ Schlanker Startup-Orchestrator für Plugin-Applikationen.

  Phasen:
    1. Splash anzeigen
    2. Core-Services registrieren (Logger, EventBroker)
    3. [HOOK] Eigene Logik (API-Login, Lizenz-Check, DB-Migration...)
    4. BPLs laden (mit Splash-Fortschritt)
    5. Plugins initialisieren
    6. MainForm erstellen + Application.Run

  Anpassbar: Einfach Code zwischen den Phasen einfügen.
  KEIN Import von Plugin.Bootstrap — dieses Unit ersetzt ihn! }

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry, Plugin.Loader,
  Plugin.Logger, Plugin.EventBroker, Plugin.ShortcutRegistry,
  uSplash;

type
  TAppStartup = class
  private
    class var FLoader: TBPLLoader;
  public
    class procedure Run; static;
    class procedure Shutdown; static;
  end;

implementation

uses
  uMain;

{ TAppStartup }

class procedure TAppStartup.Run;
var
  Splash: TAppSplash;
  Svc: IInterface;
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  BinPath, JsonFile: string;
begin
  BinPath := ExtractFilePath(ParamStr(0));
  JsonFile := TPath.Combine(BinPath, 'plugins.json');

  // --- Phase 1: Splash anzeigen ---
  Splash := TAppSplash.Create(nil);
  try
    Splash.SetAppInfo('MyApp', '1.0.0', '(c) 2025 MyCompany');
    Splash.Show;
    Application.ProcessMessages;

    // --- Phase 2: Core-Services registrieren ---
    Splash.SetStatus('Initializing...');

    if not TServiceRegistry.Instance.GetService(ILogger, Svc) then
      TServiceRegistry.Instance.RegisterService(ILogger,
        TFileLogger.Create(TPath.Combine(ExtractFilePath(ParamStr(0)), 'Logs')));

    if not TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
      TServiceRegistry.Instance.RegisterService(IEventBroker,
        TEventBroker.Create);

    if not TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
      TServiceRegistry.Instance.RegisterService(IShortcutRegistry,
        TShortcutRegistry.Create);

    // --- HOOK: Eigene Logik hier einfügen ---
    // Splash.SetStatus('Connecting to server...');
    // MyApiClient.Login(...);
    //
    // Splash.SetStatus('Checking license...');
    // LicenseManager.Validate(...);
    //
    // Splash.SetStatus('Migrating database...');
    // DatabaseMigrator.Run;

    // --- Phase 3: BPLs laden ---
    Splash.SetStatus('Loading plugins...');
    FLoader := TBPLLoader.Create(BinPath);
    FLoader.OnProgress := Splash.UpdateProgress;
    FLoader.LoadAll(JsonFile);

    // --- Phase 4: Plugins initialisieren ---
    Plugins := TServiceRegistry.Instance.GetPlugins;
    for P in Plugins do
      P.Initialize;
  finally
    // --- Phase 5: Splash schliessen ---
    Splash.Free;
  end;

  // --- Phase 6: MainForm erstellen + Application.Run ---
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end;

class procedure TAppStartup.Shutdown;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  // 1. Plugins finalisieren (BPLs + Frames noch aktiv)
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    try
      P.Finalize;
    except
      // Fehler beim Finalisieren nicht propagieren
    end;
  end;

  // 2. MainForm freigeben BEVOR BPLs entladen werden
  //    (Kind-Frames deren Klassen in BPL-Memory liegen)
  if Assigned(Application) and Assigned(Application.MainForm) then
    Application.MainForm.Free;

  // 3. Lokale Interface-Referenzen lösen (zeigen auf BPL-Objekte!)
  P := nil;
  Plugins := nil;

  // 4. Registry-Referenzen lösen (BPLs noch geladen → _Release sicher)
  TServiceRegistry.Instance.ClearAll;

  // 5. BPLs entladen (alles bereits aufgeräumt)
  if Assigned(FLoader) then
  begin
    FLoader.UnloadAll;
    FreeAndNil(FLoader);
  end;

  // 6. Leere Registry zerstören
  TServiceRegistry.ReleaseInstance;
end;

end.
