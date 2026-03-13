unit PluginGamma.View;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Memo, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox;

type
  TPluginGammaFrame = class(TFrame)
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

procedure TPluginGammaFrame.Log(const ATopic, ASender: string);
begin
  if ASender <> '' then
    memLog.Lines.Add(Format('[%s] %s (von %s)', [FormatDateTime('hh:nn:ss', Now), ATopic, ASender]))
  else
    memLog.Lines.Add(Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), ATopic]));
end;

procedure TPluginGammaFrame.btnSendNextClick(Sender: TObject);
var
  Svc: IInterface;
  Data: TStringList;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    Data := TStringList.Create;
    try
      Data.Values['sender'] := 'Gamma';
      (Svc as IEventBroker).Publish('andromeda', Data);
    finally
      Data.Free;
    end;
  end;
end;

procedure TPluginGammaFrame.btnBroadcastClick(Sender: TObject);
var
  Svc: IInterface;
  Data: TStringList;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    Data := TStringList.Create;
    try
      Data.Values['sender'] := 'Gamma';
      (Svc as IEventBroker).Publish('broadcast', Data);
    finally
      Data.Free;
    end;
  end;
end;

end.
