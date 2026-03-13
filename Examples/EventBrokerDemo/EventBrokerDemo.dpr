program EventBrokerDemo;

uses
  System.SysUtils, System.IOUtils, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry, Plugin.Loader, Plugin.EventBroker,
  uMain in 'Source\uMain.pas' {frmEventBrokerMain};

{$R *.res}

var
  Loader: TBPLLoader;

procedure RunAndShutdown;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  // Plugins laden + initialisieren
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
    P.Initialize;

  // MainForm erstellen + App starten (blockiert)
  Application.CreateForm(TfrmEventBrokerMain, frmEventBrokerMain);
  Application.Run;

  // === Shutdown — Reihenfolge ist kritisch! ===

  // 1. Plugins finalisieren (Frames + BPLs noch aktiv)
  for P in Plugins do
    try P.Finalize; except end;

  // 2. MainForm freigeben BEVOR BPLs entladen werden
  //    (Kind-Frames deren Klassen in BPL-Memory liegen)
  if Assigned(Application) and Assigned(Application.MainForm) then
    Application.MainForm.Free;
  frmEventBrokerMain := nil;

  // 3. Lokale Interface-Refs loesen (zeigen auf BPL-Objekte!)
  P := nil;
  Plugins := nil;

  // 4. Registry-Referenzen loesen (BPLs noch geladen → _Release sicher)
  TServiceRegistry.Instance.ClearAll;

  // 5. BPLs entladen
  Loader.UnloadAll;

  // 6. Leere Registry zerstoeren
  TServiceRegistry.ReleaseInstance;
end;

begin
  Application.Initialize;

  TServiceRegistry.Instance.RegisterService(IEventBroker, TEventBroker.Create);

  Loader := TBPLLoader.Create(ExtractFilePath(ParamStr(0)));
  try
    Loader.LoadAll(TPath.Combine(ExtractFilePath(ParamStr(0)), 'plugins.json'));
    RunAndShutdown;
  finally
    Loader.Free;
  end;
end.
