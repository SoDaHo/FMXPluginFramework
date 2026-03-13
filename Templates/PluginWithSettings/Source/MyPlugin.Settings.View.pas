unit MyPlugin.Settings.View;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation;

type
  TMyPluginSettingsFrame = class(TFrame)
    lblPlaceholder: TLabel;
  end;

implementation

{$R *.fmx}

end.
