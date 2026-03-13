unit Plugin.Loader;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.JSON,
  System.Generics.Collections
  {$IFDEF DEBUG}{$IFDEF MSWINDOWS}, Winapi.Windows{$ENDIF}{$ENDIF};

type
  TLoadProgressEvent = procedure(const APluginName: string;
    ACurrent, ATotal: Integer) of object;

  // Validation hook: return True to allow loading, False to reject
  TValidateModuleEvent = function(const AFilePath: string): Boolean of object;

  // Called when a module is skipped (not found, validation failed, load error)
  TModuleSkippedEvent = procedure(const APluginName, AReason: string) of object;

  TBPLLoader = class
  private
    FLoadedPackages: TList<HMODULE>;
    FBinPath: string;
    FOnProgress: TLoadProgressEvent;
    FOnValidateModule: TValidateModuleEvent;
    FOnModuleSkipped: TModuleSkippedEvent;
    procedure DoProgress(const AName: string; ACurrent, ATotal: Integer);
    procedure DoModuleSkipped(const AName, AReason: string);
  public
    constructor Create; overload;
    constructor Create(const ABinPath: string); overload;
    destructor Destroy; override;

    procedure LoadAll; overload;
    procedure LoadAll(const APluginsJsonPath: string); overload;
    procedure UnloadAll;

    property OnProgress: TLoadProgressEvent read FOnProgress write FOnProgress;
    // Optional: called before LoadPackage. Reject by returning False.
    property OnValidateModule: TValidateModuleEvent read FOnValidateModule write FOnValidateModule;
    // Optional: called when a module is skipped (reason: not found, validation, load error)
    property OnModuleSkipped: TModuleSkippedEvent read FOnModuleSkipped write FOnModuleSkipped;
  end;

implementation

{ TBPLLoader }

constructor TBPLLoader.Create;
begin
  Create(ExtractFilePath(ParamStr(0)));
end;

constructor TBPLLoader.Create(const ABinPath: string);
begin
  inherited Create;
  FBinPath := ABinPath;
  FLoadedPackages := TList<HMODULE>.Create;
end;

destructor TBPLLoader.Destroy;
begin
  FLoadedPackages.Free;
  inherited;
end;

procedure TBPLLoader.DoProgress(const AName: string; ACurrent, ATotal: Integer);
begin
  if Assigned(FOnProgress) then
    FOnProgress(AName, ACurrent, ATotal);
end;

procedure TBPLLoader.DoModuleSkipped(const AName, AReason: string);
begin
  if Assigned(FOnModuleSkipped) then
    FOnModuleSkipped(AName, AReason);
end;

procedure TBPLLoader.LoadAll;
begin
  LoadAll(TPath.Combine(FBinPath, 'plugins.json'));
end;

procedure TBPLLoader.LoadAll(const APluginsJsonPath: string);
var
  JsonText: string;
  JsonObj: TJSONObject;
  PluginsArr: TJSONArray;
  Entry: TJSONValue;
  PluginName, FileName, BPLPath: string;
  Required: Boolean;
  Handle: HMODULE;
  I, Total: Integer;
begin
  if not TFile.Exists(APluginsJsonPath) then
    raise EFileNotFoundException.CreateFmt(
      'plugins.json not found: %s', [APluginsJsonPath]);

  JsonText := TFile.ReadAllText(APluginsJsonPath, TEncoding.UTF8);
  JsonObj := nil;
  try
    JsonObj := TJSONObject.ParseJSONValue(JsonText) as TJSONObject;
    if JsonObj = nil then
      raise Exception.CreateFmt('Invalid JSON in %s', [APluginsJsonPath]);
    PluginsArr := JsonObj.GetValue<TJSONArray>('plugins');
    if PluginsArr = nil then
      raise Exception.CreateFmt('Missing "plugins" array in %s', [APluginsJsonPath]);
    Total := PluginsArr.Count;

    for I := 0 to Total - 1 do
    begin
      Entry := PluginsArr.Items[I];
      PluginName := Entry.GetValue<string>('name');
      FileName := Entry.GetValue<string>('file');
      Required := Entry.GetValue<Boolean>('required');

      {$IF NOT (DEFINED(MSWINDOWS) OR DEFINED(MACOS) OR DEFINED(LINUX))}
        {$MESSAGE ERROR 'Unsupported platform — add BPL naming convention here'}
      {$ENDIF}
      BPLPath := TPath.Combine(FBinPath,
        {$IFDEF MSWINDOWS}FileName + '.bpl'{$ENDIF}
        {$IFDEF MACOS}'bpl' + FileName + '.dylib'{$ENDIF}
        {$IFDEF LINUX}'bpl' + FileName + '.so'{$ENDIF});

      if not TFile.Exists(BPLPath) then
      begin
        if Required then
          raise EFileNotFoundException.CreateFmt(
            'Required module not found: %s (%s)', [PluginName, BPLPath])
        else
        begin
          DoModuleSkipped(PluginName, 'File not found');
          DoProgress(PluginName, I + 1, Total);
          Continue;
        end;
      end;

      // Validation hook: reject module if callback returns False
      if Assigned(FOnValidateModule) and not FOnValidateModule(BPLPath) then
      begin
        if Required then
          raise Exception.CreateFmt(
            'Required module failed validation: %s', [PluginName])
        else
        begin
          DoModuleSkipped(PluginName, 'Validation failed');
          DoProgress(PluginName, I + 1, Total);
          Continue;
        end;
      end;

      try
        Handle := LoadPackage(BPLPath);
        FLoadedPackages.Add(Handle);
        DoProgress(PluginName, I + 1, Total);
      except
        on E: Exception do
        begin
          if Required then
            raise Exception.CreateFmt(
              'Required module "%s" failed to load: %s',
              [PluginName, E.Message])
          else
          begin
            DoModuleSkipped(PluginName, E.Message);
            DoProgress(PluginName, I + 1, Total);
          end;
        end;
      end;
    end;
  finally
    JsonObj.Free;
  end;
end;

procedure TBPLLoader.UnloadAll;
var
  I: Integer;
begin
  for I := FLoadedPackages.Count - 1 downto 0 do
  begin
    try
      UnloadPackage(FLoadedPackages[I]);
    except
      {$IFDEF DEBUG}
      on E: Exception do
      begin
        {$IFDEF MSWINDOWS}
        OutputDebugString(PChar('UnloadPackage failed: ' + E.Message));
        {$ELSE}
        WriteLn('UnloadPackage failed: ' + E.Message);
        {$ENDIF}
      end;
      {$ENDIF}
    end;
  end;
  FLoadedPackages.Clear;
end;

end.
