unit PluginSearch.Main;

interface

uses
  System.SysUtils, System.Classes,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginSearch = class(TInterfacedObject, IPlugin)
  private
    procedure HandleFind;
    procedure HandleGoToLine;
  public
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;
  end;

implementation

function TPluginSearch.GetPluginID: string;
begin
  Result := 'demo.search';
end;

function TPluginSearch.GetPluginName: string;
begin
  Result := 'PluginSearch';
end;

function TPluginSearch.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginSearch.GetDescription: string;
begin
  Result := 'ShortcutDemo: Suche mit Keybindings';
end;

function TPluginSearch.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginSearch.Initialize;
var
  Svc: IInterface;
  Shortcuts: IShortcutRegistry;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
  begin
    Shortcuts := Svc as IShortcutRegistry;
    Shortcuts.RegisterAction('Search', 'Find', 'Find',
      Ord('F') or scCtrl, HandleFind, nil);
    Shortcuts.RegisterAction('Search', 'GoToLine', 'Go to line',
      Ord('G') or scCtrl, HandleGoToLine, nil);
  end;
end;

procedure TPluginSearch.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    (Svc as IShortcutRegistry).UnregisterPlugin('Search');
end;

procedure TPluginSearch.HandleFind;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginSearch: Find executed (Ctrl+F)');
end;

procedure TPluginSearch.HandleGoToLine;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginSearch: GoToLine executed (Ctrl+G)');
end;

initialization
  var Plugin := TPluginSearch.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginSearch', 'Search', '1.0.0',
      'Shortcuts: Ctrl+F (Find), Ctrl+G (GoToLine)'));
end.
