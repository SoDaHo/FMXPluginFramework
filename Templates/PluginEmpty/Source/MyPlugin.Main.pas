unit MyPlugin.Main;

interface

uses
  System.SysUtils,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  // Eigene Interfaces brauchen eine GUID, sonst funktioniert Supports()
  // und GetService() nicht! GUID generieren: Strg+Shift+G in der IDE.
  //
  // IMyService = interface
  //   ['{HIER-GUID-EINFÜGEN}']
  //   procedure DoSomething;
  // end;

  TMyPlugin = class(TInterfacedObject, IPlugin)
  public
    { IPlugin }
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;
  end;

implementation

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
  // TODO: Plugin-Initialisierung (Services holen, Daten laden, etc.)

  // Shortcut registrieren (uses System.Classes für ShortCut() hinzufügen):
  // var Shortcuts: IShortcutRegistry;
  // if TServiceRegistry.Instance.GetService(IShortcutRegistry, IInterface(Shortcuts)) then
  //   Shortcuts.RegisterAction('MyPlugin', 'DoSomething', 'Aktion ausführen',
  //     ShortCut(Ord('D'), [ssCtrl]), HandleDoSomething, nil);
end;

procedure TMyPlugin.Finalize;
begin
  // TODO: Aufräumen (Referenzen lösen, Daten speichern, etc.)

  // Shortcuts abmelden:
  // var Shortcuts: IShortcutRegistry;
  // if TServiceRegistry.Instance.GetService(IShortcutRegistry, IInterface(Shortcuts)) then
  //   Shortcuts.UnregisterPlugin('MyPlugin');
end;

initialization
  var Plugin := TMyPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('MyPlugin', 'My Plugin', '1.0.0',
      'Beschreibung des Plugins'));

end.
