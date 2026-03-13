program SecureBootstrapApp;

{$R *.res}

// Thin Bootstrapper: Validiert BPLs per Hash und Authenticode BEVOR sie geladen werden.
// DCC_UsePackage = rtl;fmx (KEIN FMXPluginFramework!)
// Gesamte WinVerifyTrust-Logik steckt jetzt in Plugin.PreLoader.

uses
  System.SysUtils,
  Winapi.Windows,
  Plugin.PreLoader in '..\..\Helpers\Plugin.PreLoader.pas';

type
  TRunAppProc = procedure; stdcall;

var
  BinPath: string;
  Validator: TPreLoadValidator;
  FrameworkHandle, CoreHandle: HMODULE;
  RunApp: TRunAppProc;
begin
  BinPath := ExtractFilePath(ParamStr(0));

  Validator := TPreLoadValidator.Create(BinPath + 'plugins.json');
  try
    {$IFDEF RELEASE}
    // Eigene Signatur pruefen
    if not Validator.VerifyAuthenticode(ParamStr(0)) then
    begin
      MessageBox(0, 'EXE-Signaturprüfung fehlgeschlagen!',
        'SecureBootstrap', MB_ICONERROR or MB_OK);
      Halt(1);
    end;

    // Framework-BPL Signatur pruefen BEVOR sie geladen wird
    if not Validator.VerifyAuthenticode(BinPath + 'FMXPluginFramework.bpl') then
    begin
      MessageBox(0, 'Framework-BPL Signaturprüfung fehlgeschlagen!',
        'SecureBootstrap', MB_ICONERROR or MB_OK);
      Halt(1);
    end;

    // CoreUI-BPL Signatur pruefen BEVOR sie geladen wird
    if not Validator.VerifyAuthenticode(BinPath + 'SecureBootstrap.Core.bpl') then
    begin
      MessageBox(0, 'Core-BPL Signaturprüfung fehlgeschlagen!',
        'SecureBootstrap', MB_ICONERROR or MB_OK);
      Halt(1);
    end;
    {$ENDIF}

    // Hash-Prüfung gegen Manifest (Debug + Release)
    if not Validator.VerifyHash(BinPath + 'FMXPluginFramework.bpl') then
    begin
      MessageBox(0, 'Framework-BPL Hash-Prüfung fehlgeschlagen!',
        'SecureBootstrap', MB_ICONERROR or MB_OK);
      Halt(1);
    end;

    if not Validator.VerifyHash(BinPath + 'SecureBootstrap.Core.bpl') then
    begin
      MessageBox(0, 'Core-BPL Hash-Prüfung fehlgeschlagen!',
        'SecureBootstrap', MB_ICONERROR or MB_OK);
      Halt(1);
    end;
  finally
    Validator.Free;
  end;

  // Packages laden — AUSSERHALB von DllMain/Loader Lock
  FrameworkHandle := LoadPackage(BinPath + 'FMXPluginFramework.bpl');
  CoreHandle := LoadPackage(BinPath + 'SecureBootstrap.Core.bpl');

  // RunApp-Einsprungspunkt in CoreUI finden
  @RunApp := GetProcAddress(CoreHandle, 'RunApp');
  if not Assigned(RunApp) then
  begin
    MessageBox(0, 'RunApp nicht in SecureBootstrap.Core.bpl gefunden!',
      'SecureBootstrap', MB_ICONERROR or MB_OK);
    Halt(1);
  end;

  // App starten — NACH LoadPackage, Loader Lock freigegeben
  RunApp;

  UnloadPackage(CoreHandle);
  UnloadPackage(FrameworkHandle);
end.
