unit Plugin.UI.MainForm;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Layouts, FMX.Menus,
  FMX.StdCtrls, FMX.Controls.Presentation,
  Plugin.Interfaces, Plugin.ServiceRegistry, Plugin.UI.Settings;

type
  TPluginMainForm = class;

  // Prevents Release-build crashes: TForm._AddRef/_Release are no-ops,
  // so an INavigationHost reference to the form can outlive it.
  // TNavigationAdapter is a proper TInterfacedObject with ref-counting.
  TNavigationAdapter = class(TInterfacedObject, INavigationHost)
  private
    FForm: TPluginMainForm;
  public
    constructor Create(AForm: TPluginMainForm);
    procedure ShowFrame(AFrame: TFrame);
    procedure NavigateBack;
    procedure ShowSettings;
  end;

  TPluginMainForm = class(TForm)
    layContent: TLayout;
    MainMenu: TMainMenu;
    mnuFile: TMenuItem;
    mnuFileExit: TMenuItem;
    mnuView: TMenuItem;
    mnuExtras: TMenuItem;
    mnuSettings: TMenuItem;
    pnlStatus: TPanel;
    lblStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure mnuFileExitClick(Sender: TObject);
    procedure mnuSettingsClick(Sender: TObject);
  private
    FCurrentFrame: TFrame;
    FFrameStack: TList<TFrame>;
    FSettingsFrame: TPluginSettingsFrame;
    FPluginsInitialized: Boolean;
    FNavAdapter: INavigationHost;
    procedure SwitchToFrame(AFrame: TFrame);
    procedure BuildViewMenu;
    procedure BuildPluginMenus;
    procedure OnViewMenuClick(Sender: TObject);
    procedure OnPluginMenuClick(Sender: TObject);
  public
    procedure ShowFrame(AFrame: TFrame);
    procedure NavigateBack;
    procedure ShowSettings;
    procedure AfterPluginsLoaded; virtual;
  end;

var
  PluginMainForm: TPluginMainForm;

implementation

{$R *.fmx}

{ TNavigationAdapter }

constructor TNavigationAdapter.Create(AForm: TPluginMainForm);
begin
  inherited Create;
  FForm := AForm;
end;

procedure TNavigationAdapter.ShowFrame(AFrame: TFrame);
begin
  FForm.ShowFrame(AFrame);
end;

procedure TNavigationAdapter.NavigateBack;
begin
  FForm.NavigateBack;
end;

procedure TNavigationAdapter.ShowSettings;
begin
  FForm.ShowSettings;
end;

{ TPluginMainForm }

procedure TPluginMainForm.FormCreate(Sender: TObject);
begin
  FCurrentFrame := nil;
  FFrameStack := TList<TFrame>.Create;
  FPluginsInitialized := False;
  FNavAdapter := TNavigationAdapter.Create(Self);
end;

procedure TPluginMainForm.FormDestroy(Sender: TObject);
begin
  FNavAdapter := nil;
  FFrameStack.Free;
end;

procedure TPluginMainForm.FormShow(Sender: TObject);
begin
  if not FPluginsInitialized then
  begin
    FPluginsInitialized := True;
    AfterPluginsLoaded;
  end;
end;

procedure TPluginMainForm.AfterPluginsLoaded;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  SV: IStartupView;
  FrameCount, SettingsCount: Integer;
  StartupFound: Boolean;
begin
  // NavigationHost via Adapter registrieren (nicht Self — TForm hat kein Refcounting)
  TServiceRegistry.Instance.RegisterService(INavigationHost, FNavAdapter);

  // Menüs aufbauen
  BuildViewMenu;
  BuildPluginMenus;

  Plugins := TServiceRegistry.Instance.GetPlugins;
  FrameCount := 0;
  SettingsCount := Length(TServiceRegistry.Instance.GetSettingsProviders);
  StartupFound := False;

  // IStartupView hat Vorrang
  for P in Plugins do
  begin
    if Supports(P, IFrameProvider) then
      Inc(FrameCount);
    if not StartupFound and Supports(P, IStartupView, SV) then
    begin
      ShowFrame(SV.GetStartupFrame(Self));
      StartupFound := True;
    end;
  end;

  // Fallback: erstes IFrameProvider
  if not StartupFound then
    for P in Plugins do
      if Supports(P, IFrameProvider, FP) then
      begin
        ShowFrame(FP.GetEditorFrame(Self));
        Break;
      end;

  lblStatus.Text := Format('%d Plugins | %d Frames | %d Settings',
    [Length(Plugins), FrameCount, SettingsCount]);
end;

procedure TPluginMainForm.BuildViewMenu;
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  MI: TMenuItem;
begin
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    if Supports(P, IFrameProvider, FP) then
    begin
      MI := TMenuItem.Create(mnuView);
      MI.Text := FP.GetDisplayName;
      MI.Tag := mnuView.ItemsCount;
      MI.OnClick := OnViewMenuClick;
      mnuView.AddObject(MI);
    end;
  end;
end;

procedure TPluginMainForm.OnViewMenuClick(Sender: TObject);
var
  Plugins: TArray<IPlugin>;
  P: IPlugin;
  FP: IFrameProvider;
  Idx, Current: Integer;
begin
  Idx := TMenuItem(Sender).Tag;
  Current := 0;
  Plugins := TServiceRegistry.Instance.GetPlugins;
  for P in Plugins do
  begin
    if Supports(P, IFrameProvider, FP) then
    begin
      if Current = Idx then
      begin
        ShowFrame(FP.GetEditorFrame(Self));
        Exit;
      end;
      Inc(Current);
    end;
  end;
end;

procedure TPluginMainForm.BuildPluginMenus;
var
  Providers: TArray<IMenuProvider>;
  MP: IMenuProvider;
  Items: TArray<TMenuItemDef>;
  Def: TMenuItemDef;
  TopItems: TDictionary<string, TMenuItem>;
  MI, ParentMI: TMenuItem;
begin
  Providers := TServiceRegistry.Instance.GetMenuProviders;
  TopItems := TDictionary<string, TMenuItem>.Create;
  try
    for MP in Providers do
    begin
      Items := MP.GetMenuItems;
      // Erst Top-Level-Items anlegen
      for Def in Items do
      begin
        if Def.ParentID = '' then
        begin
          MI := TMenuItem.Create(MainMenu);
          MI.Text := Def.Caption;
          MI.TagString := Def.ID;
          MainMenu.InsertObject(MainMenu.ItemsCount - 1, MI);
          TopItems.Add(Def.ID, MI);
        end;
      end;
      // Dann Sub-Items anlegen
      for Def in Items do
      begin
        if Def.ParentID <> '' then
        begin
          if TopItems.TryGetValue(Def.ParentID, ParentMI) then
          begin
            MI := TMenuItem.Create(ParentMI);
            MI.Text := Def.Caption;
            MI.TagString := Def.ID;
            MI.OnClick := OnPluginMenuClick;
            ParentMI.AddObject(MI);
          end;
        end;
      end;
    end;
  finally
    TopItems.Free;
  end;
end;

procedure TPluginMainForm.OnPluginMenuClick(Sender: TObject);
var
  MenuID: string;
  Providers: TArray<IMenuProvider>;
  MP: IMenuProvider;
begin
  MenuID := TMenuItem(Sender).TagString;
  Providers := TServiceRegistry.Instance.GetMenuProviders;
  for MP in Providers do
    MP.ExecuteMenuItem(MenuID);
end;

procedure TPluginMainForm.SwitchToFrame(AFrame: TFrame);
var
  LC: IFrameLifecycle;
begin
  if Assigned(FCurrentFrame) then
  begin
    if Supports(FCurrentFrame, IFrameLifecycle, LC) then
      LC.BeforeDeactivate;
    FCurrentFrame.Visible := False;
    if Supports(FCurrentFrame, IFrameLifecycle, LC) then
      LC.AfterDeactivate;
  end;
  if Supports(AFrame, IFrameLifecycle, LC) then
    LC.BeforeActivate;
  AFrame.Parent := layContent;
  AFrame.Align := TAlignLayout.Client;
  AFrame.Visible := True;
  if Supports(AFrame, IFrameLifecycle, LC) then
    LC.AfterActivate;
  FCurrentFrame := AFrame;
end;

procedure TPluginMainForm.ShowFrame(AFrame: TFrame);
begin
  if AFrame = FCurrentFrame then
    Exit;
  if Assigned(FCurrentFrame) then
    FFrameStack.Add(FCurrentFrame);
  SwitchToFrame(AFrame);
end;

procedure TPluginMainForm.NavigateBack;
begin
  if FFrameStack.Count = 0 then
    Exit;
  SwitchToFrame(FFrameStack.Last);
  FFrameStack.Delete(FFrameStack.Count - 1);
end;

procedure TPluginMainForm.mnuFileExitClick(Sender: TObject);
begin
  Close;
end;

procedure TPluginMainForm.ShowSettings;
var
  SettingsCount: Integer;
begin
  SettingsCount := Length(TServiceRegistry.Instance.GetSettingsProviders);
  if SettingsCount = 0 then
  begin
    lblStatus.Text := 'No settings providers registered';
    Exit;
  end;

  if FSettingsFrame = nil then
  begin
    FSettingsFrame := TPluginSettingsFrame.Create(Self);
    FSettingsFrame.ShowSettings;
  end;
  ShowFrame(FSettingsFrame);
  lblStatus.Text := Format('Settings (%d providers)', [SettingsCount]);
end;

procedure TPluginMainForm.mnuSettingsClick(Sender: TObject);
begin
  ShowSettings;
end;

end.
