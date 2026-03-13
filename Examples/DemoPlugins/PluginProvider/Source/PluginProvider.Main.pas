unit PluginProvider.Main;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  Plugin.Interfaces, Plugin.ServiceRegistry,
  CustomService.Intf;

type
  TDataStore = class(TInterfacedObject, IDataStore)
  private
    FData: TDictionary<string, string>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetValue(const AKey, AValue: string);
    function GetValue(const AKey: string): string;
    function GetAllKeys: TArray<string>;
    procedure Clear;
  end;

  TPluginProvider = class(TInterfacedObject, IPlugin)
  public
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;
  end;

implementation

{ TDataStore }

constructor TDataStore.Create;
begin
  inherited;
  FData := TDictionary<string, string>.Create;
end;

destructor TDataStore.Destroy;
begin
  FData.Free;
  inherited;
end;

procedure TDataStore.SetValue(const AKey, AValue: string);
begin
  FData.AddOrSetValue(AKey, AValue);
end;

function TDataStore.GetValue(const AKey: string): string;
begin
  if not FData.TryGetValue(AKey, Result) then
    Result := '';
end;

function TDataStore.GetAllKeys: TArray<string>;
begin
  Result := FData.Keys.ToArray;
end;

procedure TDataStore.Clear;
begin
  FData.Clear;
end;

{ TPluginProvider }

function TPluginProvider.GetPluginID: string;
begin
  Result := 'demo.provider';
end;

function TPluginProvider.GetPluginName: string;
begin
  Result := 'PluginProvider';
end;

function TPluginProvider.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginProvider.GetDescription: string;
begin
  Result := 'CustomServiceDemo: Stellt IWeatherService bereit';
end;

function TPluginProvider.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginProvider.Initialize;
var
  Svc: IInterface;
begin
  if not TServiceRegistry.Instance.GetService(IDataStore, Svc) then
    TServiceRegistry.Instance.RegisterService(IDataStore, TDataStore.Create);

  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginProvider: IDataStore registered');
end;

procedure TPluginProvider.Finalize;
begin
end;

initialization
  TServiceRegistry.Instance.RegisterPlugin(TPluginProvider.Create);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginProvider', 'Data Store Provider', '1.0.0',
      'Provides IDataStore as custom service'));
end.
