unit PluginBeta.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginBeta = class(TInterfacedObject, IPlugin, IFrameProvider)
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
  PluginBeta.View;

function TPluginBeta.GetPluginID: string;
begin
  Result := 'demo.beta';
end;

function TPluginBeta.GetPluginName: string;
begin
  Result := 'PluginBeta';
end;

function TPluginBeta.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginBeta.GetDescription: string;
begin
  Result := 'EventBroker-Demo: Subscriber';
end;

function TPluginBeta.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginBeta.Initialize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Subscribe('beta', HandleEvent);
    (Svc as IEventBroker).Subscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginBeta.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Unsubscribe('beta', HandleEvent);
    (Svc as IEventBroker).Unsubscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginBeta.HandleEvent(const ATopic: string; const AData: TObject);
var
  SenderName: string;
begin
  SenderName := '';
  if (AData <> nil) and (AData is TStringList) then
    SenderName := TStringList(AData).Values['sender'];
  if FFrame <> nil then
    TPluginBetaFrame(FFrame).Log(ATopic, SenderName);
end;

function TPluginBeta.GetDisplayName: string;
begin
  Result := 'Beta';
end;

function TPluginBeta.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FFrame = nil then
    FFrame := TPluginBetaFrame.Create(AOwner);
  Result := FFrame;
end;

initialization
  var Plugin := TPluginBeta.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginBeta', 'Beta', '1.0.0',
      'EventBroker Demo - Topics: beta, broadcast'));
end.
