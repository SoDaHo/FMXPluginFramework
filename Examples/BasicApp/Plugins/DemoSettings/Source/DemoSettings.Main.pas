unit DemoSettings.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TDemoSettingsPlugin = class(TInterfacedObject, IPlugin, IPluginSettings)
  private
    FSettingsFrame: TFrame;
  public
    { IPlugin }
    function GetPluginID: string;
    function GetPluginName: string;
    function GetPluginVersion: string;
    function GetDescription: string;
    function GetPluginIcon: string;
    procedure Initialize;
    procedure Finalize;

    { IPluginSettings }
    function GetSettingsCount: Integer;
    function GetSettingsCaption(AIndex: Integer): string;
    function GetSettingsFrame(AIndex: Integer; AOwner: TComponent): TFrame;
    procedure LoadSettings;
    procedure SaveSettings;
  end;

implementation

uses
  DemoSettings.Settings.View;

{ TDemoSettingsPlugin }

function TDemoSettingsPlugin.GetPluginID: string;
begin
  Result := 'demo.settings';
end;

function TDemoSettingsPlugin.GetPluginName: string;
begin
  Result := 'DemoSettings';
end;

function TDemoSettingsPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TDemoSettingsPlugin.GetDescription: string;
begin
  Result := 'Demo-Plugin mit Settings-Seiten';
end;

function TDemoSettingsPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TDemoSettingsPlugin.Initialize;
begin
  LoadSettings;
end;

procedure TDemoSettingsPlugin.Finalize;
begin
  SaveSettings;
end;

function TDemoSettingsPlugin.GetSettingsCount: Integer;
begin
  Result := 1;
end;

function TDemoSettingsPlugin.GetSettingsCaption(AIndex: Integer): string;
begin
  Result := 'Demo Settings';
end;

function TDemoSettingsPlugin.GetSettingsFrame(AIndex: Integer; AOwner: TComponent): TFrame;
begin
  if FSettingsFrame = nil then
    FSettingsFrame := TDemoSettingsView.Create(AOwner);
  Result := FSettingsFrame;
end;

procedure TDemoSettingsPlugin.LoadSettings;
begin
  // TODO: Settings laden
end;

procedure TDemoSettingsPlugin.SaveSettings;
begin
  // TODO: Settings speichern
end;

initialization
  var Plugin := TDemoSettingsPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterSettingsProvider(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('DemoSettings', 'Demo Settings', '1.0.0',
      'Plugin mit Settings-Seite'));

end.
