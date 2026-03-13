unit DemoMenu.Main;

interface

uses
  System.SysUtils, System.UITypes,
  FMX.Dialogs,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TDemoMenuPlugin = class(TInterfacedObject, IPlugin, IMenuProvider)
  public
    { IPlugin }
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;

    { IMenuProvider }
    function GetMenuItems: TArray<TMenuItemDef>;
    procedure ExecuteMenuItem(const AID: string);
  end;

implementation

{ TDemoMenuPlugin }

function TDemoMenuPlugin.GetPluginID: string;
begin
  Result := 'demo.menu';
end;

function TDemoMenuPlugin.GetPluginName: string;
begin
  Result := 'DemoMenu';
end;

function TDemoMenuPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TDemoMenuPlugin.GetDescription: string;
begin
  Result := 'Demo-Plugin mit eigenem Menu';
end;

function TDemoMenuPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TDemoMenuPlugin.Initialize;
begin
  // nichts zu tun
end;

procedure TDemoMenuPlugin.Finalize;
begin
  // nichts zu tun
end;

function TDemoMenuPlugin.GetMenuItems: TArray<TMenuItemDef>;
begin
  Result := [
    TMenuItemDef.Create('demo', 'Demo', '', 100),
    TMenuItemDef.Create('demo.hello', 'Hello World', 'demo', 0),
    TMenuItemDef.Create('demo.about', 'About', 'demo', 1)
  ];
end;

procedure TDemoMenuPlugin.ExecuteMenuItem(const AID: string);
begin
  if AID = 'demo.hello' then
    MessageDlg('Hello World from the DemoMenu plugin!',
      TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0)
  else if AID = 'demo.about' then
    MessageDlg('DemoMenu v1.0.0 - Demonstrates IMenuProvider',
      TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
end;

initialization
  var Plugin := TDemoMenuPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterMenuProvider(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('DemoMenu', 'Demo Menu', '1.0.0',
      'Plugin with custom menu items'));

end.
