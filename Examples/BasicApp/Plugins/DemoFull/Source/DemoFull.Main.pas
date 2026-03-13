unit DemoFull.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TDemoFullPlugin = class(TInterfacedObject, IPlugin, IFrameProvider, IPluginSettings)
  private
    FEditorFrame: TFrame;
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

    { IFrameProvider }
    function GetDisplayName: string;
    function GetEditorFrame(AOwner: TComponent): TFrame;

    { IPluginSettings }
    function GetSettingsCount: Integer;
    function GetSettingsCaption(AIndex: Integer): string;
    function GetSettingsFrame(AIndex: Integer; AOwner: TComponent): TFrame;
    procedure LoadSettings;
    procedure SaveSettings;
  end;

implementation

uses
  DemoFull.View,
  DemoFull.Settings.View;

{ TDemoFullPlugin }

function TDemoFullPlugin.GetPluginID: string;
begin
  Result := 'demo.full';
end;

function TDemoFullPlugin.GetPluginName: string;
begin
  Result := 'DemoFull';
end;

function TDemoFullPlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TDemoFullPlugin.GetDescription: string;
begin
  Result := 'Demo-Plugin mit Frame, Settings, Menu und StartupView';
end;

function TDemoFullPlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TDemoFullPlugin.Initialize;
begin
  LoadSettings;
end;

procedure TDemoFullPlugin.Finalize;
begin
  SaveSettings;
end;

function TDemoFullPlugin.GetDisplayName: string;
begin
  Result := 'Demo Full';
end;

function TDemoFullPlugin.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FEditorFrame = nil then
    FEditorFrame := TDemoFullView.Create(AOwner);
  Result := FEditorFrame;
end;

function TDemoFullPlugin.GetSettingsCount: Integer;
begin
  Result := 1;
end;

function TDemoFullPlugin.GetSettingsCaption(AIndex: Integer): string;
begin
  Result := 'Demo Full';
end;

function TDemoFullPlugin.GetSettingsFrame(AIndex: Integer; AOwner: TComponent): TFrame;
begin
  if FSettingsFrame = nil then
    FSettingsFrame := TDemoFullSettingsView.Create(AOwner);
  Result := FSettingsFrame;
end;

procedure TDemoFullPlugin.LoadSettings;
begin
  // TODO: Settings laden
end;

procedure TDemoFullPlugin.SaveSettings;
begin
  // TODO: Settings speichern
end;

initialization
  var Plugin := TDemoFullPlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterSettingsProvider(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('DemoFull', 'Demo Full', '1.0.0',
      'Plugin mit Frame und Settings'));

end.
