unit Plugin.PreLoader;

{ Pre-Load-Helper für Thin-Bootstrapper-EXEs.
  Diese Unit wird DIREKT in die EXE kompiliert (NICHT in ein Package).
  Sie enthält alle Prüflogik die VOR LoadPackage laufen muss:
  - SHA256-Hash-Verifikation gegen Manifest
  - WinVerifyTrust (Authenticode) für signierte BPLs
  Projekte können diese Unit frei anpassen ohne das Framework zu ändern. }

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.JSON,
  System.Hash, System.Generics.Collections
  {$IFDEF MSWINDOWS}, Winapi.Windows{$ENDIF};

type
  TPreLoadValidator = class
  private
    FHashes: TDictionary<string, string>;
    procedure LoadManifest(const AManifestPath: string);
  public
    constructor Create(const AManifestPath: string);
    destructor Destroy; override;

    // BPL-Hash gegen Manifest prüfen
    function VerifyHash(const AFilePath: string): Boolean;

    // Authenticode-Signatur prüfen (Windows)
    class function VerifyAuthenticode(const AFilePath: string): Boolean;

    // Eigene EXE prüfen
    class function VerifySelf: Boolean;

    // SHA256-Hash berechnen
    class function ComputeHash(const AFilePath: string): string;
  end;

implementation

{$IFDEF MSWINDOWS}
const
  WINTRUST_ACTION_GENERIC_VERIFY_V2: TGUID = '{00AAC56B-CD44-11d0-8CC2-00C04FC295EE}';
  WTD_UI_NONE            = 2;
  WTD_CHOICE_FILE        = 1;
  WTD_REVOKE_NONE        = 0;
  WTD_STATEACTION_VERIFY = 1;
  WTD_STATEACTION_CLOSE  = 2;

type
  PWinTrustFileInfo = ^TWinTrustFileInfo;
  TWinTrustFileInfo = record
    cbStruct:       DWORD;
    pcwszFilePath:  PWideChar;
    hFile:          THandle;
    pgKnownSubject: PGUID;
  end;

  PWinTrustData = ^TWinTrustData;
  TWinTrustData = record
    cbStruct:            DWORD;
    pPolicyCallbackData: Pointer;
    pSIPClientData:      Pointer;
    dwUIChoice:          DWORD;
    fdwRevocationChecks: DWORD;
    dwUnionChoice:       DWORD;
    pFile:               PWinTrustFileInfo;
    dwStateAction:       DWORD;
    hWVTStateData:       THandle;
    pwszURLReference:    PWideChar;
    dwProvFlags:         DWORD;
    dwUIContext:         DWORD;
  end;

function WinVerifyTrust(hwnd: HWND; const ActionID: TGUID;
  ActionData: Pointer): Longint; stdcall; external 'wintrust.dll';
{$ENDIF}

{ TPreLoadValidator }

constructor TPreLoadValidator.Create(const AManifestPath: string);
begin
  inherited Create;
  FHashes := TDictionary<string, string>.Create;
  if TFile.Exists(AManifestPath) then
    LoadManifest(AManifestPath);
end;

destructor TPreLoadValidator.Destroy;
begin
  FHashes.Free;
  inherited;
end;

procedure TPreLoadValidator.LoadManifest(const AManifestPath: string);
var
  JsonText: string;
  JsonObj: TJSONObject;
  PluginsArr: TJSONArray;
  Entry: TJSONValue;
  FileName, Hash: string;
  I: Integer;
begin
  JsonText := TFile.ReadAllText(AManifestPath, TEncoding.UTF8);
  JsonObj := TJSONObject.ParseJSONValue(JsonText) as TJSONObject;
  try
    PluginsArr := JsonObj.GetValue<TJSONArray>('plugins');
    for I := 0 to PluginsArr.Count - 1 do
    begin
      Entry := PluginsArr.Items[I];
      FileName := Entry.GetValue<string>('file');
      if Entry.TryGetValue<string>('sha256', Hash) and (Hash <> '') then
        FHashes.AddOrSetValue(FileName.ToLower, Hash.ToLower);
    end;
  finally
    JsonObj.Free;
  end;
end;

function TPreLoadValidator.VerifyHash(const AFilePath: string): Boolean;
var
  BaseName, ExpectedHash: string;
begin
  BaseName := TPath.GetFileNameWithoutExtension(AFilePath).ToLower;

  if not FHashes.TryGetValue(BaseName, ExpectedHash) then
    Exit(True);

  if not TFile.Exists(AFilePath) then
    Exit(False);

  Result := ComputeHash(AFilePath) = ExpectedHash;
end;

class function TPreLoadValidator.VerifyAuthenticode(const AFilePath: string): Boolean;
{$IFDEF MSWINDOWS}
var
  FileInfo: TWinTrustFileInfo;
  TrustData: TWinTrustData;
  Status: Longint;
begin
  if not FileExists(AFilePath) then
    Exit(False);

  FillChar(FileInfo, SizeOf(FileInfo), 0);
  FileInfo.cbStruct := SizeOf(FileInfo);
  FileInfo.pcwszFilePath := PWideChar(AFilePath);

  FillChar(TrustData, SizeOf(TrustData), 0);
  TrustData.cbStruct := SizeOf(TrustData);
  TrustData.dwUIChoice := WTD_UI_NONE;
  TrustData.fdwRevocationChecks := WTD_REVOKE_NONE;
  TrustData.dwUnionChoice := WTD_CHOICE_FILE;
  TrustData.pFile := @FileInfo;
  TrustData.dwStateAction := WTD_STATEACTION_VERIFY;

  Status := WinVerifyTrust(INVALID_HANDLE_VALUE,
    WINTRUST_ACTION_GENERIC_VERIFY_V2, @TrustData);

  TrustData.dwStateAction := WTD_STATEACTION_CLOSE;
  WinVerifyTrust(INVALID_HANDLE_VALUE,
    WINTRUST_ACTION_GENERIC_VERIFY_V2, @TrustData);

  Result := (Status = 0);
end;
{$ELSE}
begin
  Result := True;
end;
{$ENDIF}

class function TPreLoadValidator.VerifySelf: Boolean;
begin
  Result := VerifyAuthenticode(ParamStr(0));
end;

class function TPreLoadValidator.ComputeHash(const AFilePath: string): string;
begin
  Result := THashSHA2.GetHashStringFromFile(AFilePath).ToLower;
end;

end.
