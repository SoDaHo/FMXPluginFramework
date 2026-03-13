unit Plugin.ServiceRegistry;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  Plugin.Interfaces;

type
  TServiceRegistry = class
  private
    class var FInstance: TServiceRegistry;
    FLock: TObject;
    FPlugins: TList<IPlugin>;
    FServices: TDictionary<TGUID, IInterface>;
    FMenuProviders: TList<IMenuProvider>;
    FSettingsProviders: TList<IPluginSettings>;
    FPackageInfos: TList<TPackageInfo>;
  public
    class function Instance: TServiceRegistry;
    class procedure ReleaseInstance;

    /// Alle Interface-Listen leeren (löst _Release WÄHREND BPLs noch geladen sind).
    /// Muss VOR UnloadAll aufgerufen werden!
    procedure ClearAll;

    constructor Create;
    destructor Destroy; override;

    // Plugins
    procedure RegisterPlugin(const APlugin: IPlugin);
    function GetPlugins: TArray<IPlugin>;

    // Generic Services (ILogger, IEventBroker, INavigationHost, domain-spezifische...)
    procedure RegisterService(const AIID: TGUID; const AService: IInterface);
    function GetService(const AIID: TGUID; out AService: IInterface): Boolean;

    // Menu
    procedure RegisterMenuProvider(const AProvider: IMenuProvider);
    function GetMenuProviders: TArray<IMenuProvider>;

    // Settings
    procedure RegisterSettingsProvider(const AProvider: IPluginSettings);
    function GetSettingsProviders: TArray<IPluginSettings>;

    // Package Info
    procedure RegisterPackageInfo(const AInfo: TPackageInfo);
    function GetPackageInfos: TArray<TPackageInfo>;
  end;

implementation

{ TServiceRegistry }

class function TServiceRegistry.Instance: TServiceRegistry;
begin
  // First call must come from the main thread (typically in initialization
  // sections during LoadPackage). Not double-check locked by design —
  // BPL loading is inherently single-threaded.
  if FInstance = nil then
    FInstance := TServiceRegistry.Create;
  Result := FInstance;
end;

class procedure TServiceRegistry.ReleaseInstance;
begin
  FreeAndNil(FInstance);
end;

procedure TServiceRegistry.ClearAll;
begin
  TMonitor.Enter(FLock);
  try
    FPlugins.Clear;
    FServices.Clear;
    FMenuProviders.Clear;
    FSettingsProviders.Clear;
    FPackageInfos.Clear;
  finally
    TMonitor.Exit(FLock);
  end;
end;

constructor TServiceRegistry.Create;
begin
  inherited Create;
  FLock := TObject.Create;
  FPlugins := TList<IPlugin>.Create;
  FServices := TDictionary<TGUID, IInterface>.Create;
  FMenuProviders := TList<IMenuProvider>.Create;
  FSettingsProviders := TList<IPluginSettings>.Create;
  FPackageInfos := TList<TPackageInfo>.Create;
end;

destructor TServiceRegistry.Destroy;
begin
  FPackageInfos.Free;
  FSettingsProviders.Free;
  FMenuProviders.Free;
  FServices.Free;
  FPlugins.Free;
  FLock.Free;
  inherited;
end;

// === Plugins ===

procedure TServiceRegistry.RegisterPlugin(const APlugin: IPlugin);
begin
  TMonitor.Enter(FLock);
  try
    FPlugins.Add(APlugin);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TServiceRegistry.GetPlugins: TArray<IPlugin>;
begin
  TMonitor.Enter(FLock);
  try
    Result := FPlugins.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;
end;

// === Generic Services ===

procedure TServiceRegistry.RegisterService(const AIID: TGUID; const AService: IInterface);
begin
  TMonitor.Enter(FLock);
  try
    FServices.AddOrSetValue(AIID, AService);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TServiceRegistry.GetService(const AIID: TGUID; out AService: IInterface): Boolean;
begin
  TMonitor.Enter(FLock);
  try
    Result := FServices.TryGetValue(AIID, AService);
  finally
    TMonitor.Exit(FLock);
  end;
end;

// === Menu ===

procedure TServiceRegistry.RegisterMenuProvider(const AProvider: IMenuProvider);
begin
  TMonitor.Enter(FLock);
  try
    FMenuProviders.Add(AProvider);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TServiceRegistry.GetMenuProviders: TArray<IMenuProvider>;
begin
  TMonitor.Enter(FLock);
  try
    Result := FMenuProviders.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;
end;

// === Settings ===

procedure TServiceRegistry.RegisterSettingsProvider(const AProvider: IPluginSettings);
begin
  TMonitor.Enter(FLock);
  try
    FSettingsProviders.Add(AProvider);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TServiceRegistry.GetSettingsProviders: TArray<IPluginSettings>;
begin
  TMonitor.Enter(FLock);
  try
    Result := FSettingsProviders.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;
end;

// === Package Info ===

procedure TServiceRegistry.RegisterPackageInfo(const AInfo: TPackageInfo);
begin
  TMonitor.Enter(FLock);
  try
    FPackageInfos.Add(AInfo);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TServiceRegistry.GetPackageInfos: TArray<TPackageInfo>;
begin
  TMonitor.Enter(FLock);
  try
    Result := FPackageInfos.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;
end;

end.
