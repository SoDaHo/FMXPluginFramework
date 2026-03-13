unit DemoFrame.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms,
  Plugin.Interfaces, Plugin.ServiceRegistry;

type
  TDemoFramePlugin = class(TInterfacedObject, IPlugin, IFrameProvider)
  private
    FEditorFrame: TFrame;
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
  end;

implementation

uses
  DemoFrame.View;

{ TDemoFramePlugin }

function TDemoFramePlugin.GetPluginID: string;
begin
  Result := 'demo.frame';
end;

function TDemoFramePlugin.GetPluginName: string;
begin
  Result := 'DemoFrame';
end;

function TDemoFramePlugin.GetPluginVersion: string;
begin
  Result := '1.0.0';
end;

function TDemoFramePlugin.GetDescription: string;
begin
  Result := 'Demo-Plugin mit Editor-Frame';
end;

function TDemoFramePlugin.GetPluginIcon: string;
begin
  Result := '';
end;

procedure TDemoFramePlugin.Initialize;
begin
  // Frame wird on-demand erstellt
end;

procedure TDemoFramePlugin.Finalize;
begin
  // nichts zu tun — Frame-Owner räumt auf
end;

function TDemoFramePlugin.GetDisplayName: string;
begin
  Result := 'Demo Frame';
end;

function TDemoFramePlugin.GetEditorFrame(AOwner: TComponent): TFrame;
begin
  if FEditorFrame = nil then
    FEditorFrame := TDemoFrameView.Create(AOwner);
  Result := FEditorFrame;
end;

initialization
  var Plugin := TDemoFramePlugin.Create;
  TServiceRegistry.Instance.RegisterPlugin(Plugin);
  TServiceRegistry.Instance.RegisterPackageInfo(
    TPackageInfo.Create('DemoFrame', 'Demo Frame', '1.0.0',
      'Plugin mit UI-Frame'));

end.
