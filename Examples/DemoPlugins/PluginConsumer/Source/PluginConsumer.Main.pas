unit PluginConsumer.Main;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginConsumer = class(TInterfacedObject, IPlugin, IFrameProvider)
  private
    FFrame: TFrame;
  public
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;
    function GetDisplayName: string;
    function GetEditorFrame(AOwner: TComponent): TFrame;
  end;

implementation

uses
  PluginConsumer.View;

function TPluginConsumer.GetPluginID: string;
begin
  Result := 'demo.consumer';
end;

function TPluginConsumer.GetPluginName: string;
begin
  Result := 'PluginConsumer';
end;

function TPluginConsumer.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginConsumer.GetDescription: string;
begin
  Result := 'CustomServiceDemo: Nutzt IWeatherService';
end;

function TPluginConsumer.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginConsumer.Initialize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginConsumer: ready (uses IDataStore from PluginProvider)');
end;

procedure TPluginConsumer.Finalize;
begin
  FreeAndNil(FFrame);
end;

function TPluginConsumer.GetDisplayName: string;
begin
  Result := 'DataStore Consumer';
end;

function TPluginConsumer.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FFrame = nil then
    FFrame := TfrmConsumerView.Create(AOwner);
  Result := FFrame;
end;

initialization
  TServiceRegistry.Instance.RegisterPlugin(TPluginConsumer.Create);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginConsumer', 'Data Store Consumer', '1.0.0',
      'Uses IDataStore as custom service'));
end.
