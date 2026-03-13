program ShortcutDemo;

uses
  System.SysUtils, System.IOUtils, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry, Plugin.Loader,
  Plugin.EventBroker, Plugin.ShortcutRegistry,
  uMain in 'Source\uMain.pas' {frmShortcutMain},
  uShortcutTable in 'Source\uShortcutTable.pas' {frmShortcutTable};

{$R *.res}

var
  Loader: TBPLLoader;

procedure RunAndShutdown;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
    P.Initialize;

  Application.CreateForm(TfrmShortcutMain, frmShortcutMain);
  Application.Run;

  // === Shutdown ===
  for P in Plugins do
    try P.Finalize; except end;

  if Assigned(Application) and Assigned(Application.MainForm) then
    Application.MainForm.Free;
  frmShortcutMain := nil;

  P := nil;
  Plugins := nil;

  TServiceRegistry.Instance.ClearAll;
  Loader.UnloadAll;
  TServiceRegistry.ReleaseInstance;
end;

begin
  Application.Initialize;

  TServiceRegistry.Instance.RegisterService(IEventBroker, TEventBroker.Create);
  TServiceRegistry.Instance.RegisterService(IShortcutRegistry, TShortcutRegistry.Create);

  Loader := TBPLLoader.Create(ExtractFilePath(ParamStr(0)));
  try
    Loader.LoadAll(TPath.Combine(ExtractFilePath(ParamStr(0)), 'plugins.json'));
    RunAndShutdown;
  finally
    Loader.Free;
  end;
end.
