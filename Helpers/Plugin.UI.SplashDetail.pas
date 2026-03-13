unit Plugin.UI.SplashDetail;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls, FMX.Objects,
  FMX.Layouts, FMX.Controls.Presentation;

type
  TPluginSplashDetail = class(TForm)
    layHeader: TLayout;
    lblAppName: TLabel;
    lblVersion: TLabel;
    scrollPlugins: TVertScrollBox;
    rectStatus: TRectangle;
    lblStatus: TLabel;
    lblCopyright: TLabel;
  private
    procedure AddPluginLine(const AText: string; ASuccess: Boolean);
  public
    procedure UpdateProgress(const APluginName: string;
      ACurrent, ATotal: Integer);
    procedure SetAppInfo(const AName, AVersion, ACopyright: string);
  end;

implementation

{$R *.fmx}

{ TPluginSplashDetail }

procedure TPluginSplashDetail.SetAppInfo(const AName, AVersion, ACopyright: string);
begin
  lblAppName.Text := AName;
  lblVersion.Text := 'Version ' + AVersion;
  if ACopyright <> '' then
    lblCopyright.Text := ACopyright;
end;

procedure TPluginSplashDetail.AddPluginLine(const AText: string; ASuccess: Boolean);
var
  Lbl: TLabel;
begin
  Lbl := TLabel.Create(scrollPlugins);
  Lbl.Parent := scrollPlugins;
  Lbl.Align := TAlignLayout.Top;
  Lbl.Size.Height := 22;
  Lbl.Size.PlatformDefault := False;
  Lbl.StyledSettings := [];
  Lbl.TextSettings.Font.Size := 12;
  if ASuccess then
    Lbl.TextSettings.FontColor := TAlphaColorRec.White
  else
    Lbl.TextSettings.FontColor := TAlphaColorRec.Red;
  Lbl.Text := AText;
end;

procedure TPluginSplashDetail.UpdateProgress(const APluginName: string;
  ACurrent, ATotal: Integer);
var
  IsError: Boolean;
  DisplayName: string;
begin
  IsError := APluginName.Contains('[ERROR]') or APluginName.Contains('[SKIP]');
  DisplayName := APluginName.Replace(' [ERROR]', '').Replace(' [SKIP]', '');

  if IsError then
    AddPluginLine('  ' + DisplayName + ' - skipped', False)
  else
    AddPluginLine('  ' + DisplayName, True);

  if ACurrent >= ATotal then
    lblStatus.Text := Format('All %d plugins loaded', [ATotal])
  else
    lblStatus.Text := Format('Loading %s... (%d/%d)', [DisplayName, ACurrent, ATotal]);

  Application.ProcessMessages;
end;

end.
