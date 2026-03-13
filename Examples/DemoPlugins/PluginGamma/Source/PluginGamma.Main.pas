unit PluginGamma.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginGamma = class(TInterfacedObject, IPlugin, IFrameProvider)
  private
    FFrame: TFrame;
    procedure HandleEvent(const ATopic: string; const AData: TObject);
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
  PluginGamma.View;

function TPluginGamma.GetPluginID: string;
begin
  Result := 'demo.gamma';
end;

function TPluginGamma.GetPluginName: string;
begin
  Result := 'PluginGamma';
end;

function TPluginGamma.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginGamma.GetDescription: string;
begin
  Result := 'EventBroker-Demo: Subscriber';
end;

function TPluginGamma.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginGamma.Initialize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Subscribe('gamma', HandleEvent);
    (Svc as IEventBroker).Subscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginGamma.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Unsubscribe('gamma', HandleEvent);
    (Svc as IEventBroker).Unsubscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginGamma.HandleEvent(const ATopic: string; const AData: TObject);
var
  SenderName: string;
begin
  SenderName := '';
  if (AData <> nil) and (AData is TStringList) then
    SenderName := TStringList(AData).Values['sender'];
  if FFrame <> nil then
    TPluginGammaFrame(FFrame).Log(ATopic, SenderName);
end;

function TPluginGamma.GetDisplayName: string;
begin
  Result := 'Gamma';
end;

function TPluginGamma.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FFrame = nil then
    FFrame := TPluginGammaFrame.Create(AOwner);
  Result := FFrame;
end;

initialization
  var Plugin := TPluginGamma.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginGamma', 'Gamma', '1.0.0',
      'EventBroker Demo - Topics: gamma, broadcast'));
end.
