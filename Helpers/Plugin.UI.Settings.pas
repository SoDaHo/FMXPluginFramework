unit Plugin.UI.Settings;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Layouts, FMX.TreeView, FMX.Objects,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginSettingsFrame = class(TFrame)
    layHeader: TLayout;
    lblTitle: TLabel;
    layFooter: TLayout;
    lblSaveResult: TLabel;
    btnOK: TButton;
    btnCancel: TButton;
    btnApply: TButton;
    tvNav: TTreeView;
    layContent: TLayout;
    rectContentBg: TRectangle;
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnApplyClick(Sender: TObject);
    procedure tvNavChange(Sender: TObject);
  private
    FProviderItems: TObjectList<TTreeViewItem>;
    FProviderFrames: TList<TFrame>;
    FProviders: TList<IPluginSettings>;
    procedure HideAllPages;
    function IsProviderItem(AItem: TTreeViewItem): Boolean;
    function ProviderIndex(AItem: TTreeViewItem): Integer;
    procedure NavigateBack;
    procedure BuildProviderItems;
    procedure ClearProviderItems;
    procedure SaveAllProviders;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ShowSettings;
  end;

implementation

{$R *.fmx}

{ TPluginSettingsFrame }

constructor TPluginSettingsFrame.Create(AOwner: TComponent);
begin
  inherited;
  FProviderItems := TObjectList<TTreeViewItem>.Create(False);
  FProviderFrames := TList<TFrame>.Create;
  FProviders := TList<IPluginSettings>.Create;
end;

destructor TPluginSettingsFrame.Destroy;
begin
  FProviders.Free;
  FProviderFrames.Free;
  FProviderItems.Free;
  inherited;
end;

procedure TPluginSettingsFrame.ShowSettings;
begin
  lblSaveResult.Text := '';
  BuildProviderItems;

  // Ersten Eintrag selektieren falls vorhanden
  if tvNav.Count > 0 then
  begin
    tvNav.Selected := tvNav.Items[0];
    tvNavChange(tvNav);
  end;
end;

procedure TPluginSettingsFrame.BuildProviderItems;
var
  Providers: TArray<IPluginSettings>;
  PS: IPluginSettings;
  PSTree: IPluginSettingsTree;
  I, J, InsertIdx, ParentIdx: Integer;
  Item: TTreeViewItem;
  Frame: TFrame;
  ParentItems: TDictionary<Integer, TTreeViewItem>;
begin
  ClearProviderItems;

  Providers := TServiceRegistry.Instance.GetSettingsProviders;
  InsertIdx := 0;

  for I := 0 to High(Providers) do
  begin
    PS := Providers[I];
    FProviders.Add(PS);

    ParentItems := TDictionary<Integer, TTreeViewItem>.Create;
    try
      for J := 0 to PS.GetSettingsCount - 1 do
      begin
        Item := TTreeViewItem.Create(tvNav);
        Item.Text := PS.GetSettingsCaption(J);
        Item.TagString := 'provider';
        Item.Tag := FProviderFrames.Count;

        // Hierarchie bestimmen
        ParentIdx := -1;
        if Supports(PS, IPluginSettingsTree, PSTree) then
          ParentIdx := PSTree.GetSettingsParent(J);

        if (ParentIdx >= 0) and ParentItems.ContainsKey(ParentIdx) then
          ParentItems[ParentIdx].AddObject(Item)
        else
        begin
          tvNav.InsertObject(InsertIdx, Item);
          Inc(InsertIdx);
        end;

        ParentItems.Add(J, Item);
        FProviderItems.Add(Item);

        Frame := PS.GetSettingsFrame(J, layContent);
        Frame.Parent := layContent;
        Frame.Align := TAlignLayout.Client;
        Frame.Visible := False;
        FProviderFrames.Add(Frame);
      end;
    finally
      ParentItems.Free;
    end;

    PS.LoadSettings;
  end;
end;

procedure TPluginSettingsFrame.ClearProviderItems;
var
  I: Integer;
begin
  for I := FProviderItems.Count - 1 downto 0 do
    FProviderItems[I].Free;
  FProviderItems.Clear;

  for I := FProviderFrames.Count - 1 downto 0 do
    FProviderFrames[I].Visible := False;
  FProviderFrames.Clear;
  FProviders.Clear;
end;

procedure TPluginSettingsFrame.SaveAllProviders;
var
  PS: IPluginSettings;
begin
  for PS in FProviders do
    PS.SaveSettings;
end;

function TPluginSettingsFrame.IsProviderItem(AItem: TTreeViewItem): Boolean;
begin
  Result := Assigned(AItem) and (AItem.TagString = 'provider');
end;

function TPluginSettingsFrame.ProviderIndex(AItem: TTreeViewItem): Integer;
begin
  if IsProviderItem(AItem) then
    Result := AItem.Tag
  else
    Result := -1;
end;

procedure TPluginSettingsFrame.NavigateBack;
var
  Svc: IInterface;
  NavHost: INavigationHost;
begin
  if TServiceRegistry.Instance.GetService(INavigationHost, Svc) then
    if Supports(Svc, INavigationHost, NavHost) then
      NavHost.NavigateBack;
end;

procedure TPluginSettingsFrame.HideAllPages;
var
  I: Integer;
begin
  for I := 0 to FProviderFrames.Count - 1 do
    FProviderFrames[I].Visible := False;
end;

procedure TPluginSettingsFrame.tvNavChange(Sender: TObject);
var
  Item: TTreeViewItem;
  Idx: Integer;
begin
  Item := tvNav.Selected;
  if not Assigned(Item) then Exit;

  if IsProviderItem(Item) then
  begin
    Idx := ProviderIndex(Item);
    if (Idx >= 0) and (Idx < FProviderFrames.Count) then
    begin
      HideAllPages;
      FProviderFrames[Idx].Visible := True;
    end;
  end;
end;

procedure TPluginSettingsFrame.btnOKClick(Sender: TObject);
begin
  SaveAllProviders;
  NavigateBack;
end;

procedure TPluginSettingsFrame.btnCancelClick(Sender: TObject);
begin
  NavigateBack;
end;

procedure TPluginSettingsFrame.btnApplyClick(Sender: TObject);
begin
  SaveAllProviders;
  lblSaveResult.Text := 'Gespeichert!';
end;

end.
