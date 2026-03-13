unit MyPlugin.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  // Eigene Interfaces brauchen eine GUID, sonst funktioniert Supports()
  // und GetService() nicht! GUID generieren: Strg+Shift+G in der IDE.
  //
  // IMyService = interface
  //   ['{HIER-GUID-EINFÜGEN}']
  //   procedure DoSomething;
  // end;

  TMyPlugin = class(TInterfacedObject, IPlugin, IFrameProvider)
  private
    FEditorFrame: TFrame;
  public
    { IPlugin }
    function GetPluginName: string;
    function GetPluginID: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    function GetPluginVersion: string;
    procedure Initialize;
    procedure Finalize;

    { IFrameProvider }
    function GetDisplayName: string;
    function GetEditorFrame(AOwner: TComponent): TFrame;
  end;

implementation

uses
  MyPlugin.View;

{ TMyPlugin }

function TMyPlugin.GetPluginName: string;
begin
  Result := 'MyPlugin';
end;

function TMyPlugin.GetPluginID: string;
begin
  Result := 'mycompany.myplugin';
end;

function TMyPlugin.GetDescription: string;
begin
  Result := 'TODO: Plugin-Beschreibung';
end;

function TMyPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TMyPlugin.GetPluginIcon: string;
begin
  Result := '';  // Default-Icon verwenden
end;

procedure TMyPlugin.Initialize;
begin
  // TODO: Plugin-Initialisierung

  // Shortcut registrieren:
  // var Shortcuts: IShortcutRegistry;
  // if TServiceRegistry.Instance.GetService(IShortcutRegistry, IInterface(Shortcuts)) then
  //   Shortcuts.RegisterAction('MyPlugin', 'DoSomething', 'Aktion ausführen',
  //     ShortCut(Ord('D'), [ssCtrl]), HandleDoSomething, nil);
end;

procedure TMyPlugin.Finalize;
begin
  // TODO: Aufräumen

  // Shortcuts abmelden:
  // var Shortcuts: IShortcutRegistry;
  // if TServiceRegistry.Instance.GetService(IShortcutRegistry, IInterface(Shortcuts)) then
  //   Shortcuts.UnregisterPlugin('MyPlugin');
end;

{ IFrameProvider }

function TMyPlugin.GetDisplayName: string;
begin
  Result := 'My Plugin';
end;

function TMyPlugin.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FEditorFrame = nil then
    FEditorFrame := TMyPluginFrame.Create(AOwner);
  Result := FEditorFrame;
end;

initialization
  var Plugin := TMyPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('MyPlugin', 'My Plugin', '1.0.0',
      'Plugin mit UI-Frame'));

end.
