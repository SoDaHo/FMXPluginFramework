unit Plugin.Security;

interface

uses
  System.SysUtils;

type
  // Authenticode signature validator for Windows executables and BPLs.
  // Uses WinVerifyTrust API to check if a file is signed and trusted.
  TSecurityValidator = class
  public
    // Verify Authenticode signature of any PE file (EXE, DLL, BPL)
    class function VerifyAuthenticode(const AFilePath: string): Boolean;
    // Verify signature of the running executable
    class function VerifySelf: Boolean;
  end;

implementation

{$IFDEF MSWINDOWS}
uses
  Winapi.Windows;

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

class function TSecurityValidator.VerifyAuthenticode(const AFilePath: string): Boolean;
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

  // Close state handle to prevent memory leak
  TrustData.dwStateAction := WTD_STATEACTION_CLOSE;
  WinVerifyTrust(INVALID_HANDLE_VALUE,
    WINTRUST_ACTION_GENERIC_VERIFY_V2, @TrustData);

  Result := (Status = 0);
end;
{$ELSE}
begin
  // No Authenticode on non-Windows platforms
  Result := True;
end;
{$ENDIF}

class function TSecurityValidator.VerifySelf: Boolean;
begin
  Result := VerifyAuthenticode(ParamStr(0));
end;

end.
