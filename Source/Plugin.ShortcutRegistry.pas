unit Plugin.ShortcutRegistry;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  Plugin.Interfaces;

type
  /// Thread-sichere Shortcut-Verwaltung
  /// - Mehrere Plugins können denselben Shortcut registrieren
  /// - TryExecute prüft CanExecute und führt die erste passende Action aus
  /// - Callbacks werden AUSSERHALB des Locks aufgerufen (Deadlock-Schutz)
  TShortcutRegistry = class(TInterfacedObject, IShortcutRegistry)
  private
    FActions: TList<TShortcutAction>;
    FLock: TObject;
  public
    constructor Create;
    destructor Destroy; override;
    procedure RegisterAction(const APluginName, AActionName, ADescription: string;
      ADefaultShortcut: TShortCut; AOnExecute: TShortcutExecuteEvent;
      AOnCanExecute: TShortcutCanExecuteFunc);
    procedure UnregisterPlugin(const APluginName: string);
    function GetAllActions: TArray<TShortcutAction>;
    procedure UpdateShortcut(const APluginName, AActionName: string; ANewShortcut: TShortCut);
    function TryExecute(AShortcut: TShortCut): Boolean;
  end;

implementation

{ TShortcutRegistry }

constructor TShortcutRegistry.Create;
begin
  inherited Create;
  FLock := TObject.Create;
  FActions := TList<TShortcutAction>.Create;
end;

destructor TShortcutRegistry.Destroy;
begin
  FActions.Free;
  FLock.Free;
  inherited;
end;

procedure TShortcutRegistry.RegisterAction(const APluginName, AActionName, ADescription: string;
  ADefaultShortcut: TShortCut; AOnExecute: TShortcutExecuteEvent;
  AOnCanExecute: TShortcutCanExecuteFunc);
var
  Action: TShortcutAction;
begin
  Action.PluginName := APluginName;
  Action.ActionName := AActionName;
  Action.Description := ADescription;
  Action.DefaultShortcut := ADefaultShortcut;
  Action.CurrentShortcut := ADefaultShortcut;
  Action.OnExecute := AOnExecute;
  Action.OnCanExecute := AOnCanExecute;

  TMonitor.Enter(FLock);
  try
    FActions.Add(Action);
  finally
    TMonitor.Exit(FLock);
  end;
end;

procedure TShortcutRegistry.UnregisterPlugin(const APluginName: string);
var
  I: Integer;
begin
  TMonitor.Enter(FLock);
  try
    for I := FActions.Count - 1 downto 0 do
      if SameText(FActions[I].PluginName, APluginName) then
        FActions.Delete(I);
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TShortcutRegistry.GetAllActions: TArray<TShortcutAction>;
begin
  TMonitor.Enter(FLock);
  try
    Result := FActions.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;
end;

procedure TShortcutRegistry.UpdateShortcut(const APluginName, AActionName: string;
  ANewShortcut: TShortCut);
var
  I: Integer;
  Action: TShortcutAction;
begin
  TMonitor.Enter(FLock);
  try
    for I := 0 to FActions.Count - 1 do
      if SameText(FActions[I].PluginName, APluginName) and
         SameText(FActions[I].ActionName, AActionName) then
      begin
        Action := FActions[I];
        Action.CurrentShortcut := ANewShortcut;
        FActions[I] := Action;
        Exit;
      end;
  finally
    TMonitor.Exit(FLock);
  end;
end;

function TShortcutRegistry.TryExecute(AShortcut: TShortCut): Boolean;
var
  Candidates: TArray<TShortcutAction>;
  Action: TShortcutAction;
  I, Count: Integer;
begin
  // Passende Actions unter Lock sammeln
  TMonitor.Enter(FLock);
  try
    Count := 0;
    SetLength(Candidates, FActions.Count);
    for I := 0 to FActions.Count - 1 do
      if FActions[I].CurrentShortcut = AShortcut then
      begin
        Candidates[Count] := FActions[I];
        Inc(Count);
      end;
    SetLength(Candidates, Count);
  finally
    TMonitor.Exit(FLock);
  end;

  // Erste passende Action AUSSERHALB des Locks ausführen
  for Action in Candidates do
  begin
    if not Assigned(Action.OnCanExecute) or Action.OnCanExecute() then
    begin
      if Assigned(Action.OnExecute) then
        Action.OnExecute;
      Exit(True);
    end;
  end;

  Result := False;
end;

end.
