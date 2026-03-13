unit Plugin.Logger;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.DateUtils,
  Plugin.Interfaces;

type
  /// Datei-basierter Logger
  /// - Eine Datei pro Tag: YYYY-MM-DD.log
  /// - Default: EXE-Verzeichnis/Logs/, Custom-Pfad möglich
  /// - Auto-Rotation: Dateien älter als 7 Tage werden gelöscht
  /// - Thread-sicher via TMonitor
  TFileLogger = class(TInterfacedObject, ILogger)
  private
    FLogDir: string;
    FLock: TObject;
    procedure WriteLog(const ALevel, AMessage: string);
    procedure CleanOldLogs;
    function GetLogFilePath: string;
  public
    /// Erstellt Logger mit EXE-Verzeichnis/Logs als Ziel
    constructor Create; overload;
    /// Erstellt Logger mit benutzerdefiniertem Log-Verzeichnis
    constructor Create(const ALogDir: string); overload;
    destructor Destroy; override;
    procedure Info(const AMessage: string);
    procedure Warn(const AMessage: string);
    procedure Error(const AMessage: string); overload;
    procedure Error(const AMessage: string; AException: Exception); overload;
  end;

implementation

{ TFileLogger }

constructor TFileLogger.Create;
begin
  Create(TPath.Combine(ExtractFilePath(ParamStr(0)), 'Logs'));
end;

constructor TFileLogger.Create(const ALogDir: string);
begin
  inherited Create;
  FLock := TObject.Create;
  FLogDir := ALogDir;
  ForceDirectories(FLogDir);
  CleanOldLogs;
end;

destructor TFileLogger.Destroy;
begin
  FLock.Free;
  inherited;
end;

function TFileLogger.GetLogFilePath: string;
begin
  Result := TPath.Combine(FLogDir, FormatDateTime('yyyy-mm-dd', Now) + '.log');
end;

procedure TFileLogger.WriteLog(const ALevel, AMessage: string);
var
  Line: string;
  LogFile: string;
  Stream: TStreamWriter;
begin
  Line := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) +
    ' [' + ALevel + ']  ' + AMessage;

  TMonitor.Enter(FLock);
  try
    LogFile := GetLogFilePath;
    Stream := TStreamWriter.Create(LogFile, True, TEncoding.UTF8);
    try
      Stream.WriteLine(Line);
    finally
      Stream.Free;
    end;
  finally
    TMonitor.Exit(FLock);
  end;
end;

procedure TFileLogger.CleanOldLogs;
var
  Files: TArray<string>;
  F: string;
  FileDate: TDateTime;
begin
  if not TDirectory.Exists(FLogDir) then
    Exit;

  Files := TDirectory.GetFiles(FLogDir, '*.log');
  for F in Files do
  begin
    try
      FileDate := TFile.GetLastWriteTime(F);
      if DaysBetween(Now, FileDate) > 7 then
        TFile.Delete(F);
    except
    end;
  end;
end;

procedure TFileLogger.Info(const AMessage: string);
begin
  WriteLog('INFO', AMessage);
end;

procedure TFileLogger.Warn(const AMessage: string);
begin
  WriteLog('WARN', AMessage);
end;

procedure TFileLogger.Error(const AMessage: string);
begin
  WriteLog('ERROR', AMessage);
end;

procedure TFileLogger.Error(const AMessage: string; AException: Exception);
begin
  WriteLog('ERROR', AMessage + ' | ' + AException.ClassName + ': ' + AException.Message);
end;

end.
