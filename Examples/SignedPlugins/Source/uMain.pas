unit uMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Memo,
  FMX.Controls.Presentation, FMX.ScrollBox;

type
  TfrmSecurityMain = class(TForm)
    memoPlugins: TMemo;
    procedure FormCreate(Sender: TObject);
  end;

var
  frmSecurityMain: TfrmSecurityMain;

implementation

{$R *.fmx}

uses
  Plugin.Interfaces, Plugin.ServiceRegistry;

procedure TfrmSecurityMain.FormCreate(Sender: TObject);
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
begin
  memoPlugins.Lines.Clear;
  memoPlugins.Lines.Add('=== Loaded Plugins ===');
  memoPlugins.Lines.Add('');

  Plugins := TServiceRegistry.Instance.GetPlugins;

  if Length(Plugins) = 0 then
    memoPlugins.Lines.Add('No plugins loaded.')
  else
    for P in Plugins do
      memoPlugins.Lines.Add(Format('  %s  v%s',
        [P.GetPluginName, P.GetPluginVersion]));

  memoPlugins.Lines.Add('');
  memoPlugins.Lines.Add(Format('Total: %d plugin(s)', [Length(Plugins)]));
end;

end.
