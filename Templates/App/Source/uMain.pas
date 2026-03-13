unit uMain;

{ Hauptfenster mit TMultiView-Navigation und Frame-Hosting.
  Implementiert INavigationHost für Plugin-Zugriff. }

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Layouts, FMX.ListBox,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.MultiView,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TfrmMain = class(TForm, INavigationHost)
    mvNavigation: TMultiView;
    lbNavigation: TListBox;
    layContent: TLayout;
    pnlStatus: TPanel;
    lblStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure lbNavigationItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
  private
    FCurrentFrame: TFrame;
    FPreviousFrame: TFrame;
    FFrameProviders: TArray<IFrameProvider>;
    procedure BuildNavigation;
  public
    { INavigationHost }
    procedure ShowFrame(AFrame: TFrame);
    procedure NavigateBack;
    procedure ShowSettings;
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

{ TfrmMain }

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  // Als NavigationHost registrieren
  TServiceRegistry.Instance.RegisterService(INavigationHost,
    Self as INavigationHost);

  // Navigation aufbauen
  BuildNavigation;
end;

procedure TfrmMain.BuildNavigation;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  FrameCount, SettingsCount: Integer;
  ProviderList: TList<IFrameProvider>;
  Item: TListBoxItem;
begin
  ProviderList := TList<IFrameProvider>.Create;
  try
    Plugins := TServiceRegistry.Instance.GetPlugins;
    for P in Plugins do
    begin
      if Supports(P, IFrameProvider, FP) then
      begin
        Item := TListBoxItem.Create(lbNavigation);
        Item.Text := FP.GetDisplayName;
        Item.Tag := ProviderList.Count;
        lbNavigation.AddObject(Item);
        ProviderList.Add(FP);
      end;
    end;
    FFrameProviders := ProviderList.ToArray;
  finally
    ProviderList.Free;
  end;

  // Statistik
  FrameCount := Length(FFrameProviders);
  SettingsCount := Length(TServiceRegistry.Instance.GetSettingsProviders);
  lblStatus.Text := Format('%d Plugins | %d Frames | %d Settings',
    [Length(Plugins), FrameCount, SettingsCount]);

  // Erstes Frame anzeigen
  if FrameCount > 0 then
  begin
    lbNavigation.ItemIndex := 0;
    ShowFrame(FFrameProviders[0].GetEditorFrame(Self));
  end;
end;

procedure TfrmMain.lbNavigationItemClick(const Sender: TCustomListBox;
  const Item: TListBoxItem);
var
  Idx: Integer;
begin
  Idx := Item.Tag;
  if (Idx >= 0) and (Idx < Length(FFrameProviders)) then
    ShowFrame(FFrameProviders[Idx].GetEditorFrame(Self));
end;

procedure TfrmMain.ShowFrame(AFrame: TFrame);
begin
  if AFrame = FCurrentFrame then
    Exit;
  if Assigned(FCurrentFrame) then
    FCurrentFrame.Visible := False;
  FPreviousFrame := FCurrentFrame;
  AFrame.Parent := layContent;
  AFrame.Align := TAlignLayout.Client;
  AFrame.Visible := True;
  FCurrentFrame := AFrame;
end;

procedure TfrmMain.NavigateBack;
begin
  if Assigned(FPreviousFrame) then
    ShowFrame(FPreviousFrame);
end;

procedure TfrmMain.ShowSettings;
begin
  // TODO: Settings-Dialog implementieren
  // Beispiel:
  // var Providers := TServiceRegistry.Instance.GetSettingsProviders;
  // if Length(Providers) > 0 then
  //   SettingsFrame := TMySettingsFrame.Create(Self);
  //   ShowFrame(SettingsFrame);
end;

// Shortcut-Integration: OnKeyUp = FormKeyUp in .fmx hinzufügen, dann:
//
// procedure TfrmMain.FormKeyUp(Sender: TObject; var Key: Word;
//   var KeyChar: WideChar; Shift: TShiftState);
// var
//   Shortcuts: IShortcutRegistry;
//   SC: TShortCut;
// begin
//   SC := ShortCut(Key, Shift);
//   if TServiceRegistry.Instance.GetService(IShortcutRegistry, IInterface(Shortcuts)) then
//     if Shortcuts.TryExecute(SC) then
//       Key := 0;
// end;

end.
