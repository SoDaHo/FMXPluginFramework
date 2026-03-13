unit Plugin.UI.Splash;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation;

type
  TPluginSplash = class(TForm)
    lblAppName: TLabel;
    lblVersion: TLabel;
    pbProgress: TProgressBar;
    lblStatus: TLabel;
  public
    procedure UpdateProgress(const APluginName: string;
      ACurrent, ATotal: Integer);
    procedure SetAppInfo(const AName, AVersion: string);
  end;

implementation

{$R *.fmx}

{ TPluginSplash }

procedure TPluginSplash.SetAppInfo(const AName, AVersion: string);
begin
  lblAppName.Text := AName;
  lblVersion.Text := 'Version ' + AVersion;
end;

procedure TPluginSplash.UpdateProgress(const APluginName: string;
  ACurrent, ATotal: Integer);
begin
  if ATotal > 0 then
    pbProgress.Value := (ACurrent / ATotal) * 100
  else
    pbProgress.Value := 0;
  lblStatus.Text := Format('Loading %s...', [APluginName]);
  Application.ProcessMessages;
end;

end.
