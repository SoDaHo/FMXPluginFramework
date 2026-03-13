unit PluginEditor.Main;

interface

uses
  System.SysUtils, System.Classes,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TPluginEditor = class(TInterfacedObject, IPlugin)
  private
    procedure HandleSave;
    procedure HandleNew;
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

function TPluginEditor.GetPluginID: string;
begin
  Result := 'demo.editor';
end;

function TPluginEditor.GetPluginName: string;
begin
  Result := 'PluginEditor';
end;

function TPluginEditor.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TPluginEditor.GetDescription: string;
begin
  Result := 'ShortcutDemo: Editor mit Keybindings';
end;

function TPluginEditor.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TPluginEditor.Initialize;
var
  Svc: IInterface;
  Shortcuts: IShortcutRegistry;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
  begin
    Shortcuts := Svc as IShortcutRegistry;
    Shortcuts.RegisterAction('Editor', 'Save', 'Save document',
      Ord('S') or scCtrl, HandleSave, nil);
    Shortcuts.RegisterAction('Editor', 'New', 'New document',
      Ord('N') or scCtrl, HandleNew, nil);
  end;
end;

procedure TPluginEditor.Finalize;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    (Svc as IShortcutRegistry).UnregisterPlugin('Editor');
end;

procedure TPluginEditor.HandleSave;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginEditor: Save executed (Ctrl+S)');
end;

procedure TPluginEditor.HandleNew;
var
  Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Svc) then
    (Svc as ILogger).Info('PluginEditor: New executed (Ctrl+N)');
end;

initialization
  var Plugin := TPluginEditor.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('PluginEditor', 'Editor', '1.0.0',
      'Shortcuts: Ctrl+S (Save), Ctrl+N (New)'));
end.
