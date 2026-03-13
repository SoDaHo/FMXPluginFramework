unit UnsignedOptional.Main;

interface

uses
  System.SysUtils,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TUnsignedOptionalPlugin = class(TInterfacedObject, IPlugin)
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

{ TUnsignedOptionalPlugin }

function TUnsignedOptionalPlugin.GetPluginID: string;
begin
  Result := 'demo.unsigned.optional';
end;

function TUnsignedOptionalPlugin.GetPluginName: string;
begin
  Result := 'UnsignedOptional';
end;

function TUnsignedOptionalPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TUnsignedOptionalPlugin.GetDescription: string;
begin
  Result := 'Optionales unsigniertes Demo-Plugin';
end;

function TUnsignedOptionalPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TUnsignedOptionalPlugin.Initialize;
var
  Logger: IInterface;
  Log: ILogger;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Logger) then
  begin
    Supports(Logger, ILogger, Log);
    Log.Info('UnsignedOptional: initialized (optional, unsigniert)');
  end;
end;

procedure TUnsignedOptionalPlugin.Finalize;
begin
end;

initialization
  var Plugin := TUnsignedOptionalPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('UnsignedOptional', 'Unsigned Optional', '1.0.0',
      'Demo: Unsigniertes optionales Plugin'));

end.
