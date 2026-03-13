unit DemoFull.Settings.View;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls,
  FMX.Controls.Presentation;

type
  TDemoFullSettingsView = class(TFrame)
    lblTitle: TLabel;
    lblInfo: TLabel;
  end;

implementation

{$R *.fmx}

end.
