unit PluginConsumer.View;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.ScrollBox, FMX.Memo,
  FMX.Edit,
  Plugin.Interfaces, Plugin.ServiceRegistry,
  CustomService.Intf;

type
  TfrmConsumerView = class(TFrame)
    lblTitle: TLabel;
    layInput: TLayout;
    edtKey: TEdit;
    edtValue: TEdit;
    btnStore: TButton;
    btnLoad: TButton;
    btnShowAll: TButton;
    btnClear: TButton;
    memResult: TMemo;
    procedure btnStoreClick(Sender: TObject);
    procedure btnLoadClick(Sender: TObject);
    procedure btnShowAllClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
  private
    function GetDataStore: IDataStore;
    procedure Log(const AMsg: string);
  end;

implementation

{$R *.fmx}

function TfrmConsumerView.GetDataStore: IDataStore;
var
  Svc: IInterface;
begin
  Result := nil;
  if TServiceRegistry.Instance.GetService(IDataStore, Svc) then
    Result := Svc as IDataStore;
end;

procedure TfrmConsumerView.Log(const AMsg: string);
begin
  memResult.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
end;

procedure TfrmConsumerView.btnStoreClick(Sender: TObject);
var
  DS: IDataStore;
begin
  DS := GetDataStore;
  if DS = nil then
  begin
    Log('ERROR: IDataStore not available');
    Exit;
  end;
  if edtKey.Text = '' then
  begin
    Log('Please enter a key');
    Exit;
  end;
  DS.SetValue(edtKey.Text, edtValue.Text);
  Log(Format('Stored: %s = %s', [edtKey.Text, edtValue.Text]));
end;

procedure TfrmConsumerView.btnLoadClick(Sender: TObject);
var
  DS: IDataStore;
  Val: string;
begin
  DS := GetDataStore;
  if DS = nil then
  begin
    Log('ERROR: IDataStore not available');
    Exit;
  end;
  if edtKey.Text = '' then
  begin
    Log('Please enter a key');
    Exit;
  end;
  Val := DS.GetValue(edtKey.Text);
  if Val <> '' then
    Log(Format('Loaded: %s = %s', [edtKey.Text, Val]))
  else
    Log(Format('Key "%s" not found', [edtKey.Text]));
end;

procedure TfrmConsumerView.btnShowAllClick(Sender: TObject);
var
  DS: IDataStore;
  Keys: TArray<string>;
  K: string;
begin
  DS := GetDataStore;
  if DS = nil then
  begin
    Log('ERROR: IDataStore not available');
    Exit;
  end;
  Keys := DS.GetAllKeys;
  if Length(Keys) = 0 then
  begin
    Log('Store is empty');
    Exit;
  end;
  Log(Format('--- %d entries ---', [Length(Keys)]));
  for K in Keys do
    Log(Format('  %s = %s', [K, DS.GetValue(K)]));
end;

procedure TfrmConsumerView.btnClearClick(Sender: TObject);
var
  DS: IDataStore;
begin
  DS := GetDataStore;
  if DS = nil then
  begin
    Log('ERROR: IDataStore not available');
    Exit;
  end;
  DS.Clear;
  Log('Store cleared');
end;

end.
