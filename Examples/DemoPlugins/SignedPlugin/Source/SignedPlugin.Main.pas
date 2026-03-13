unit SignedPlugin.Main;

interface

uses
  System.SysUtils,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TSignedPlugin = class(TInterfacedObject, IPlugin)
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

{ TSignedPlugin }

function TSignedPlugin.GetPluginID: string;
begin
  Result := 'demo.signed';
end;

function TSignedPlugin.GetPluginName: string;
begin
  Result := 'SignedPlugin';
end;

function TSignedPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TSignedPlugin.GetDescription: string;
begin
  Result := 'Signiertes Demo-Plugin';
end;

function TSignedPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TSignedPlugin.Initialize;
var
  Logger: IInterface;
  Log: ILogger;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Logger) then
  begin
    Supports(Logger, ILogger, Log);
    Log.Info('SignedPlugin: initialized (Authenticode-signiert)');
  end;
end;

procedure TSignedPlugin.Finalize;
begin
end;

initialization
  var Plugin := TSignedPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('SignedPlugin', 'Signed Plugin', '1.0.0',
      'Demo: Authenticode-signiertes Plugin'));

end.
