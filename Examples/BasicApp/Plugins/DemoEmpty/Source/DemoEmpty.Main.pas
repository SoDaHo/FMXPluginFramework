unit DemoEmpty.Main;

interface

uses
  System.SysUtils,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TDemoEmptyPlugin = class(TInterfacedObject, IPlugin)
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

{ TDemoEmptyPlugin }

function TDemoEmptyPlugin.GetPluginID: string;
begin
  Result := 'demo.empty';
end;

function TDemoEmptyPlugin.GetPluginName: string;
begin
  Result := 'DemoEmpty';
end;

function TDemoEmptyPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TDemoEmptyPlugin.GetDescription: string;
begin
  Result := 'Minimales Plugin ohne UI';
end;

function TDemoEmptyPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TDemoEmptyPlugin.Initialize;
var
  Logger: IInterface;
  Log: ILogger;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Logger) then
  begin
    Supports(Logger, ILogger, Log);
    Log.Info('DemoEmpty: initialized (pure logic plugin, no UI)');
  end;
end;

procedure TDemoEmptyPlugin.Finalize;
begin
  // nichts zu tun
end;

initialization
  var Plugin := TDemoEmptyPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('DemoEmpty', 'Demo Empty', '1.0.0',
      'Reines Logik-Plugin ohne UI'));

end.
