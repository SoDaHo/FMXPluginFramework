unit PluginAlpha.View;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Memo, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox;

type
  TPluginAlphaFrame = class(TFrame)
    lblTitle: TLabel;
    memLog: TMemo;
    layButtons: TLayout;
    btnSendNext: TButton;
    btnBroadcast: TButton;
    procedure btnSendNextClick(Sender: TObject);
    procedure btnBroadcastClick(Sender: TObject);
  public
    procedure Log(const ATopic, ASender: string);
  end;

implementation

{$R *.fmx}

uses
  Plugin.Interfaces, Plugin.ServiceRegistry;

procedure TPluginAlphaFrame.Log(const ATopic, ASender: string);
begin
  if ASender <> '' then
    memLog.Lines.Add(Format('[%s] %s (von %s)', [FormatDateTime('hh:nn:ss', Now), ATopic, ASender]))
  else
    memLog.Lines.Add(Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), ATopic]));
end;

procedure TPluginAlphaFrame.btnSendNextClick(Sender: TObject);
var
  Svc: IInterface;
  Data: TStringList;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    Data := TStringList.Create;
    try
      Data.Values['sender'] := 'Alpha';
      (Svc as IEventBroker).Publish('beta', Data);
    finally
      Data.Free;
    end;
  end;
end;

procedure TPluginAlphaFrame.btnBroadcastClick(Sender: TObject);
var
  Svc: IInterface;
  Data: TStringList;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    Data := TStringList.Create;
    try
      Data.Values['sender'] := 'Alpha';
      (Svc as IEventBroker).Publish('broadcast', Data);
    finally
      Data.Free;
    end;
  end;
end;

end.
