unit uMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts;

type
  TfrmEventBrokerMain = class(TForm)
    pnlToolbar: TPanel;
    btnAlpha: TButton;
    btnBeta: TButton;
    btnGamma: TButton;
    btnAndromeda: TButton;
    btnOpenAndromeda: TButton;
    btnBroadcast: TButton;
    layContent: TLayout;
    procedure FormCreate(Sender: TObject);
    procedure btnAlphaClick(Sender: TObject);
    procedure btnBetaClick(Sender: TObject);
    procedure btnGammaClick(Sender: TObject);
    procedure btnAndromedaClick(Sender: TObject);
    procedure btnOpenAndromedaClick(Sender: TObject);
    procedure btnBroadcastClick(Sender: TObject);
  private
    procedure PublishTopic(const ATopic: string);
  end;

var
  frmEventBrokerMain: TfrmEventBrokerMain;

implementation

{$R *.fmx}

uses
  Plugin.Interfaces, Plugin.ServiceRegistry;

procedure TfrmEventBrokerMain.FormCreate(Sender: TObject);
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  Frame: TFrame;
  I, Count: Integer;
  FrameWidth: Single;
begin
  Plugins := TServiceRegistry.Instance.GetPlugins;
  Count := 0;
  for P in Plugins do
    if Supports(P, IFrameProvider) then
      Inc(Count);

  if Count = 0 then
    Exit;

  FrameWidth := layContent.Width / Count;
  I := 0;

  for P in Plugins do
  begin
    if not Supports(P, IFrameProvider, FP) then
      Continue;

    Frame := FP.GetEditorFrame(layContent);
    Frame.Parent := layContent;
    Frame.Width := FrameWidth;

    if I < Count - 1 then
      Frame.Align := TAlignLayout.Left
    else
      Frame.Align := TAlignLayout.Client;

    Inc(I);
  end;
end;

procedure TfrmEventBrokerMain.PublishTopic(const ATopic: string);
var
  Svc: IInterface;
  Data: TStringList;
begin
  if TServiceRegistry.Instance.GetService(IEventBroker, Svc) then
  begin
    Data := TStringList.Create;
    try
      Data.Values['sender'] := 'Host';
      (Svc as IEventBroker).Publish(ATopic, Data);
    finally
      Data.Free;
    end;
  end;
end;

procedure TfrmEventBrokerMain.btnAlphaClick(Sender: TObject);
begin
  PublishTopic('alpha');
end;

procedure TfrmEventBrokerMain.btnBetaClick(Sender: TObject);
begin
  PublishTopic('beta');
end;

procedure TfrmEventBrokerMain.btnGammaClick(Sender: TObject);
begin
  PublishTopic('gamma');
end;

procedure TfrmEventBrokerMain.btnAndromedaClick(Sender: TObject);
begin
  PublishTopic('andromeda');
end;

procedure TfrmEventBrokerMain.btnOpenAndromedaClick(Sender: TObject);
begin
  PublishTopic('andromeda.show');
end;

procedure TfrmEventBrokerMain.btnBroadcastClick(Sender: TObject);
begin
  PublishTopic('broadcast');
end;

end.
