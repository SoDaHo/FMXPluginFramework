unit PluginAndromeda.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginAndromeda = class(TInterfacedObject, IPlugin)
  private
    FForm: TForm;
    FBuffer: TStringList;
    procedure HandleEvent(const ATopic: string; const AData: TObject);
    function FormatLogLine(const ATopic, ASender: string): string;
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

uses
  PluginAndromeda.View;

function TPluginAndromeda.GetPluginID: string;
begin
  Result := 'demo.andromeda';
end;

function TPluginAndromeda.GetPluginName: string;
begin
  Result := 'PluginAndromeda';
end;

function TPluginAndromeda.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginAndromeda.GetDescription: string;
begin
  Result := 'EventBroker-Demo: Bidirektional';
end;

function TPluginAndromeda.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginAndromeda.Initialize;
var
  Svc: IInterface;
begin
  FBuffer := TStringList.Create;
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Subscribe('andromeda', HandleEvent);
    (Svc as IEventBroker).Subscribe('broadcast', HandleEvent);
    (Svc as IEventBroker).Subscribe('andromeda.show', HandleEvent);
  end;
end;

procedure TPluginAndromeda.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    (Svc as IEventBroker).Unsubscribe('andromeda', HandleEvent);
    (Svc as IEventBroker).Unsubscribe('broadcast', HandleEvent);
    (Svc as IEventBroker).Unsubscribe('andromeda.show', HandleEvent);
  end;
  FreeAndNil(FForm);
  FreeAndNil(FBuffer);
end;

function TPluginAndromeda.FormatLogLine(const ATopic, ASender: string): string;
begin
  if ASender <> '' then
    Result := Format('[%s] %s (von %s)', [FormatDateTime('hh:nn:ss', Now), ATopic, ASender])
  else
    Result := Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), ATopic]);
end;

procedure TPluginAndromeda.HandleEvent(const ATopic: string; const AData: TObject);
var
  SenderName: string;
begin
  SenderName := '';
  if (AData <> nil) and (AData is TStringList) then
    SenderName := TStringList(AData).Values['sender'];

  if ATopic = 'andromeda.show' then
  begin
    if FForm = nil then
    begin
      FForm := TfrmAndromeda.Create(nil);
      if FBuffer <> nil then
      begin
        TfrmAndromeda(FForm).memLog.Lines.AddStrings(FBuffer);
        FreeAndNil(FBuffer);
      end;
    end;
    FForm.Show;
    FForm.BringToFront;
    Exit;
  end;

  if FForm <> nil then
    TfrmAndromeda(FForm).Log(ATopic, SenderName)
  else if FBuffer <> nil then
    FBuffer.Add(FormatLogLine(ATopic, SenderName));
end;

initialization
  var Plugin := TPluginAndromeda.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginAndromeda', 'Andromeda', '1.0.0',
      'EventBroker Demo - Separate Form, Topics: andromeda, broadcast'));
end.
