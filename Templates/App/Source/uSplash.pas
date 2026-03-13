unit uSplash;

{ RAD-Studio-Stil Splash Screen.
  Zeigt App-Name, Version, Plugin-Ladeliste und Status.
  Kompatibel mit TBPLLoader.OnProgress (TLoadProgressEvent). }

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls, FMX.Objects,
  FMX.Layouts, FMX.Controls.Presentation;

type
  TAppSplash = class(TForm)
    layHeader: TLayout;
    rectLogo: TRectangle;
    lblAppName: TLabel;
    lblVersion: TLabel;
    layPluginList: TLayout;
    rectStatus: TRectangle;
    lblStatus: TLabel;
    lblCopyright: TLabel;
  private
    FNextY: Single;
    procedure AddPluginLine(const AText: string; ASuccess: Boolean);
  public
    procedure SetStatus(const AMsg: string);
    procedure UpdateProgress(const APluginName: string;
      ACurrent, ATotal: Integer);
    procedure SetAppInfo(const AName, AVersion, ACopyright: string);
  end;

implementation

{$R *.fmx}

{ TAppSplash }

procedure TAppSplash.SetAppInfo(const AName, AVersion, ACopyright: string);
begin
  lblAppName.Text := AName;
  lblVersion.Text := 'Version ' + AVersion;
  if ACopyright <> '' then
    lblCopyright.Text := ACopyright;
end;

procedure TAppSplash.SetStatus(const AMsg: string);
begin
  lblStatus.Text := AMsg;
  Application.ProcessMessages;
end;

procedure TAppSplash.AddPluginLine(const AText: string; ASuccess: Boolean);
var
  Lbl: TLabel;
begin
  Lbl := TLabel.Create(layPluginList);
  Lbl.Parent := layPluginList;
  Lbl.Position.X := 0;
  Lbl.Position.Y := FNextY;
  Lbl.Size.Width := layPluginList.Width;
  Lbl.Size.Height := 22;
  Lbl.StyledSettings := [];
  Lbl.TextSettings.Font.Size := 12;
  if ASuccess then
    Lbl.TextSettings.FontColor := TAlphaColorRec.White
  else
    Lbl.TextSettings.FontColor := TAlphaColorRec.Red;
  Lbl.Text := AText;
  FNextY := FNextY + 24;
end;

procedure TAppSplash.UpdateProgress(const APluginName: string;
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
