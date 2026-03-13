unit uMain;

interface

uses
  System.SysUtils, System.Classes, System.UITypes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Memo, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TMemoLogger = class(TInterfacedObject, ILogger)
  private
    FMemo: TMemo;
  public
    constructor Create(AMemo: TMemo);
    procedure Info(const AMessage: string);
    procedure Warn(const AMessage: string);
    procedure Error(const AMessage: string); overload;
    procedure Error(const AMessage: string; AException: Exception); overload;
  end;

  TfrmCustomServiceMain = class(TForm)
    layContent: TLayout;
    splitter: TSplitter;
    memLog: TMemo;
    procedure FormCreate(Sender: TObject);
  end;

var
  frmCustomServiceMain: TfrmCustomServiceMain;

implementation

{$R *.fmx}

{ TMemoLogger }

constructor TMemoLogger.Create(AMemo: TMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TMemoLogger.Info(const AMessage: string);
begin
  FMemo.Lines.Add('[INFO] ' + AMessage);
end;

procedure TMemoLogger.Warn(const AMessage: string);
begin
  FMemo.Lines.Add('[WARN] ' + AMessage);
end;

procedure TMemoLogger.Error(const AMessage: string);
begin
  FMemo.Lines.Add('[ERROR] ' + AMessage);
end;

procedure TMemoLogger.Error(const AMessage: string; AException: Exception);
begin
  FMemo.Lines.Add(Format('[ERROR] %s: %s', [AMessage, AException.Message]));
end;

{ TfrmCustomServiceMain }

procedure TfrmCustomServiceMain.FormCreate(Sender: TObject);
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  Frame: TFrame;
begin
  TServiceRegistry.Instance.RegisterService(ILogger, TMemoLogger.Create(memLog));

  memLog.Lines.Add('=== Custom Service Demo ===');
  memLog.Lines.Add('PluginProvider provides IDataStore service.');
  memLog.Lines.Add('PluginConsumer uses IDataStore - without knowing each other.');
  memLog.Lines.Add('');

  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    if Supports(P, IFrameProvider, FP) then
    begin
      Frame := FP.GetEditorFrame(Self);
      Frame.Parent := layContent;
      Frame.Align := TAlignLayout.Client;
      Break;
    end;
  end;
end;

end.
