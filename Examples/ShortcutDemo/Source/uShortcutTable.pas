unit uShortcutTable;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox,
  FMX.Grid, FMX.Grid.Style;

type
  TfrmShortcutTable = class(TForm)
    grdShortcuts: TStringGrid;
    colShortcut: TStringColumn;
    colPlugin: TStringColumn;
    colAction: TStringColumn;
    colDescription: TStringColumn;
    procedure FormShow(Sender: TObject);
  end;

implementation

{$R *.fmx}

uses
  Plugin.Interfaces, Plugin.ServiceRegistry;

function ShortCutToStr(SC: TShortCut): string;
begin
  Result := '';
  if SC and scCtrl <> 0 then Result := Result + 'Ctrl+';
  if SC and scShift <> 0 then Result := Result + 'Shift+';
  if SC and scAlt <> 0 then Result := Result + 'Alt+';
  Result := Result + Char(SC and $FFF);
end;

procedure TfrmShortcutTable.FormShow(Sender: TObject);
var
  Svc: IInterface;
  Actions: TArray<TShortcutAction>;
  I: Integer;
begin
  grdShortcuts.RowCount := 0;
  if not TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    Exit;

  Actions := (Svc as IShortcutRegistry).GetAllActions;
  grdShortcuts.RowCount := Length(Actions);

  for I := 0 to High(Actions) do
  begin
    grdShortcuts.Cells[0, I] := ShortCutToStr(Actions[I].CurrentShortcut);
    grdShortcuts.Cells[1, I] := Actions[I].PluginName;
    grdShortcuts.Cells[2, I] := Actions[I].ActionName;
    grdShortcuts.Cells[3, I] := Actions[I].Description;
  end;
end;

end.
