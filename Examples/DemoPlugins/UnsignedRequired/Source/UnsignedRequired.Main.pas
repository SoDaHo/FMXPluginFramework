unit UnsignedRequired.Main;

interface

uses
  System.SysUtils,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TUnsignedRequiredPlugin = class(TInterfacedObject, IPlugin)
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

{ TUnsignedRequiredPlugin }

function TUnsignedRequiredPlugin.GetPluginID: string;
begin
  Result := 'demo.unsigned.required';
end;

function TUnsignedRequiredPlugin.GetPluginName: string;
begin
  Result := 'UnsignedRequired';
end;

function TUnsignedRequiredPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TUnsignedRequiredPlugin.GetDescription: string;
begin
  Result := 'Erforderliches unsigniertes Demo-Plugin';
end;

function TUnsignedRequiredPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TUnsignedRequiredPlugin.Initialize;
var
  Logger: IInterface;
  Log: ILogger;
begin
  if TServiceRegistry.Instance.GetService(ILogger, Logger) then
  begin
    Supports(Logger, ILogger, Log);
    Log.Info('UnsignedRequired: initialized (required, unsigniert)');
  end;
end;

procedure TUnsignedRequiredPlugin.Finalize;
begin
end;

initialization
  var Plugin := TUnsignedRequiredPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('UnsignedRequired', 'Unsigned Required', '1.0.0',
      'Demo: Unsigniertes required Plugin'));

end.
