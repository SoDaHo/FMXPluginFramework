unit uMain;

interface

uses
  System.SysUtils, System.Classes, System.UITypes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Memo, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox,
  Plugin.Interfaces, Plugin.ServiceRegistry,
  uShortcutTable;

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

  TfrmShortcutMain = class(TForm)
    memLog: TMemo;
    layTop: TLayout;
    lblHint: TLabel;
    btnShortcutTable: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyUp(Sender: TObject; var Key: Word;
      var KeyChar: WideChar; Shift: TShiftState);
    procedure btnShortcutTableClick(Sender: TObject);
  private
    procedure ShowRegisteredShortcuts;
  end;

var
  frmShortcutMain: TfrmShortcutMain;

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

{ TfrmShortcutMain }

procedure TfrmShortcutMain.FormCreate(Sender: TObject);
begin
  // Register memo logger so plugins can log to our memo
  TServiceRegistry.Instance.RegisterService(ILogger, TMemoLogger.Create(memLog));

  memLog.Lines.Add('=== ShortcutDemo ===');
  memLog.Lines.Add('Press registered shortcuts to trigger plugin actions.');
  memLog.Lines.Add('');

  ShowRegisteredShortcuts;
end;

function ShortCutToStr(SC: TShortCut): string;
begin
  Result := '';
  if SC and scCtrl <> 0 then Result := Result + 'Ctrl+';
  if SC and scShift <> 0 then Result := Result + 'Shift+';
  if SC and scAlt <> 0 then Result := Result + 'Alt+';
  Result := Result + Char(SC and $FFF);
end;

procedure TfrmShortcutMain.ShowRegisteredShortcuts;
var
  Svc: IInterface;
  Registry: IShortcutRegistry;
  Actions: TArray<TShortcutAction>;
  Action: TShortcutAction;
begin
  if not TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    Exit;
  Registry := Svc as IShortcutRegistry;
  Actions := Registry.GetAllActions;

  memLog.Lines.Add('Registered shortcuts:');
  for Action in Actions do
    memLog.Lines.Add(Format('  %s  ->  %s.%s (%s)',
      [ShortCutToStr(Action.CurrentShortcut), Action.PluginName, Action.ActionName, Action.Description]));
  memLog.Lines.Add('');
end;

procedure TfrmShortcutMain.btnShortcutTableClick(Sender: TObject);
var
  Frm: TfrmShortcutTable;
begin
  Frm := TfrmShortcutTable.Create(Self);
  try
    Frm.ShowModal;
  finally
    Frm.Free;
  end;
end;

procedure TfrmShortcutMain.FormKeyUp(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
var
  Svc: IInterface;
  SC: TShortCut;
begin
  SC := Key;
  if ssShift in Shift then SC := SC or scShift;
  if ssCtrl in Shift then SC := SC or scCtrl;
  if ssAlt in Shift then SC := SC or scAlt;
  if SC = 0 then Exit;
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    if (Svc as IShortcutRegistry).TryExecute(SC) then
      Key := 0;
end;

end.
