unit Plugin.Manifest;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.JSON,
  System.Hash, System.Generics.Collections;

type
  TManifestValidator = class
  private
    FHashes: TDictionary<string, string>;
    procedure LoadFromJson(const AJsonPath: string);
  public
    constructor Create(const AManifestPath: string);
    destructor Destroy; override;

    // OnValidateModule-kompatibler Callback
    function ValidateModule(const AFilePath: string): Boolean;

    // Einzelne Datei gegen Manifest prüfen
    function IsValid(const AFilePath: string): Boolean;

    // SHA256-Hash einer Datei berechnen
    class function ComputeHash(const AFilePath: string): string;
  end;

implementation

{ TManifestValidator }

constructor TManifestValidator.Create(const AManifestPath: string);
begin
  inherited Create;
  FHashes := TDictionary<string, string>.Create;
  LoadFromJson(AManifestPath);
end;

destructor TManifestValidator.Destroy;
begin
  FHashes.Free;
  inherited;
end;

procedure TManifestValidator.LoadFromJson(const AJsonPath: string);
var
  JsonText: string;
  JsonObj: TJSONObject;
  PluginsArr: TJSONArray;
  Entry: TJSONValue;
  FileName, Hash: string;
  I: Integer;
begin
  if not TFile.Exists(AJsonPath) then
    raise EFileNotFoundException.CreateFmt(
      'Manifest not found: %s', [AJsonPath]);

  JsonText := TFile.ReadAllText(AJsonPath, TEncoding.UTF8);
  JsonObj := nil;
  try
    JsonObj := TJSONObject.ParseJSONValue(JsonText) as TJSONObject;
    if JsonObj = nil then
      raise Exception.CreateFmt('Invalid JSON in %s', [AJsonPath]);
    PluginsArr := JsonObj.GetValue<TJSONArray>('plugins');
    if PluginsArr = nil then
      raise Exception.CreateFmt('Missing "plugins" array in %s', [AJsonPath]);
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

function TManifestValidator.ValidateModule(const AFilePath: string): Boolean;
begin
  Result := IsValid(AFilePath);
end;

function TManifestValidator.IsValid(const AFilePath: string): Boolean;
var
  BaseName, ExpectedHash, ActualHash: string;
begin
  // Dateiname ohne Pfad und Erweiterung extrahieren
  BaseName := TPath.GetFileNameWithoutExtension(AFilePath).ToLower;

  // Kein Hash im Manifest → Datei ist nicht gelistet → akzeptieren
  if not FHashes.TryGetValue(BaseName, ExpectedHash) then
    Exit(True);

  if not TFile.Exists(AFilePath) then
    Exit(False);

  ActualHash := ComputeHash(AFilePath);
  Result := ActualHash = ExpectedHash;
end;

class function TManifestValidator.ComputeHash(const AFilePath: string): string;
begin
  Result := THashSHA2.GetHashStringFromFile(AFilePath).ToLower;
end;

end.
