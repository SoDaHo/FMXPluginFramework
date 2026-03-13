unit Plugin.EventBroker;

interface

uses
  System.SysUtils, System.Generics.Collections,
  Plugin.Interfaces;

type
  /// Thread-sichere Publish/Subscribe Implementierung
  /// - Callbacks werden synchron im aufrufenden Thread aufgerufen
  /// - Subscribe/Unsubscribe/Publish sind Thread-sicher via TMonitor
  TEventBroker = class(TInterfacedObject, IEventBroker)
  private
    FSubscriptions: TObjectDictionary<string, TList<TEventCallback>>;
    FLock: TObject;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Subscribe(const ATopic: string; const ACallback: TEventCallback);
    procedure Unsubscribe(const ATopic: string; const ACallback: TEventCallback);
    procedure Publish(const ATopic: string; const AData: TObject = nil);
  end;

implementation

uses
  Plugin.ServiceRegistry;

{ TEventBroker }

constructor TEventBroker.Create;
begin
  inherited Create;
  FLock := TObject.Create;
  FSubscriptions := TObjectDictionary<string, TList<TEventCallback>>.Create([doOwnsValues]);
end;

destructor TEventBroker.Destroy;
begin
  FSubscriptions.Free;
  FLock.Free;
  inherited;
end;

procedure TEventBroker.Subscribe(const ATopic: string; const ACallback: TEventCallback);
var
  List: TList<TEventCallback>;
begin
  TMonitor.Enter(FLock);
  try
    if not FSubscriptions.TryGetValue(ATopic, List) then
    begin
      List := TList<TEventCallback>.Create;
      FSubscriptions.Add(ATopic, List);
    end;
    List.Add(ACallback);
  finally
    TMonitor.Exit(FLock);
  end;
end;

procedure TEventBroker.Unsubscribe(const ATopic: string; const ACallback: TEventCallback);
var
  List: TList<TEventCallback>;
begin
  TMonitor.Enter(FLock);
  try
    if FSubscriptions.TryGetValue(ATopic, List) then
      List.Remove(ACallback);
  finally
    TMonitor.Exit(FLock);
  end;
end;

procedure TEventBroker.Publish(const ATopic: string; const AData: TObject);
var
  List: TList<TEventCallback>;
  Callbacks: TArray<TEventCallback>;
  Cb: TEventCallback;
  Logger: ILogger;
  Svc: IInterface;
begin
  TMonitor.Enter(FLock);
  try
    if not FSubscriptions.TryGetValue(ATopic, List) then
      Exit;
    Callbacks := List.ToArray;
  finally
    TMonitor.Exit(FLock);
  end;

  // Callbacks AUSSERHALB des Locks aufrufen — verhindert Deadlocks
  // Exception-Isolation: Ein crashender Callback darf andere nicht blockieren
  for Cb in Callbacks do
  begin
    try
      Cb(ATopic, AData);
    except
      on E: Exception do
      begin
        if TServiceRegistry.Instance.GetService(ILogger, Svc) then
          (Svc as ILogger).Error(
            Format('EventBroker: Callback for "%s" crashed: %s', [ATopic, E.Message]), E);
      end;
    end;
  end;
end;

end.
