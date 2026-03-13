unit PluginAlpha.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginAlpha = class(TInterfacedObject, IPlugin, IFrameProvider)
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
  PluginAlpha.View;

function TPluginAlpha.GetPluginID: string;
begin
  Result := 'demo.alpha';
end;

function TPluginAlpha.GetPluginName: string;
begin
  Result := 'PluginAlpha';
end;

function TPluginAlpha.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginAlpha.GetDescription: string;
begin
  Result := 'EventBroker-Demo: Publisher';
end;

function TPluginAlpha.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginAlpha.Initialize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Subscribe('alpha', HandleEvent);
    (Svc as IEventBroker).Subscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginAlpha.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Unsubscribe('alpha', HandleEvent);
    (Svc as IEventBroker).Unsubscribe('broadcast', HandleEvent);
  end;
end;

procedure TPluginAlpha.HandleEvent(const ATopic: string; const AData: TObject);
var
  SenderName: string;
begin
  SenderName := '';
  if (AData <> nil) and (AData is TStringList) then
    SenderName := TStringList(AData).Values['sender'];
  if FFrame <> nil then
    TPluginAlphaFrame(FFrame).Log(ATopic, SenderName);
end;

function TPluginAlpha.GetDisplayName: string;
begin
  Result := 'Alpha';
end;

function TPluginAlpha.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FFrame = nil then
    FFrame := TPluginAlphaFrame.Create(AOwner);
  Result := FFrame;
end;

initialization
  var Plugin := TPluginAlpha.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginAlpha', 'Alpha', '1.0.0',
      'EventBroker Demo - Topics: alpha, broadcast'));
end.
