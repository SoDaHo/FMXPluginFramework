unit CustomService.Intf;

interface

type
  IDataStore = interface
    ['{F1A2B3C4-D5E6-4F7A-8B9C-0D1E2F3A4B5C}']
    procedure SetValue(const AKey, AValue: string);
    function GetValue(const AKey: string): string;
    function GetAllKeys: TArray<string>;
    procedure Clear;
  end;

implementation

end.
