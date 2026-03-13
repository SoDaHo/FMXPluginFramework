unit Plugin.Interfaces;

interface

uses
  System.SysUtils, System.Classes, FMX.Forms;

type
  // === Plugin Lifecycle ===

  IPlugin = interface
    ['{8A1B2C3D-4E5F-4A6B-8C7D-9E0F1A2B3C4D}']
    function GetPluginID: string;           // Eindeutige technische ID (z.B. 'mycompany.editor.3d')
    function GetPluginName: string;         // Anzeige-Name (z.B. '3D Editor Pro')
    function GetPluginVersion: string;      // Semver (z.B. '1.0.0')
    function GetDescription: string;        // Kurzbeschreibung
    function GetPluginIcon: string;         // Icon-Daten oder '' für Default (Format: Host-App-abhängig, z.B. TPath-Data, SVG via Skia4Delphi)
    procedure Initialize;
    procedure Finalize;
  end;

  // === UI Integration ===

  /// Plugin liefert einen Frame (z.B. Editor, Dashboard)
  IFrameProvider = interface
    ['{1A2B3C4D-5E6F-4A7B-8C9D-0E1F2A3B4C5D}']
    function GetDisplayName: string;
    function GetEditorFrame(AOwner: TComponent): TFrame;
  end;

  /// Plugin liefert Settings-Seiten für die Host-App
  IPluginSettings = interface
    ['{6C3D4E5F-6A7B-4C8D-9E0F-1A2B3C4D5E6F}']
    function GetSettingsCount: Integer;
    function GetSettingsCaption(AIndex: Integer): string;
    function GetSettingsFrame(AIndex: Integer; AOwner: TComponent): TFrame;
    procedure LoadSettings;
    procedure SaveSettings;
  end;

  /// Optionale Erweiterung: Hierarchische Settings (Baumstruktur)
  IPluginSettingsTree = interface
    ['{8E4F5A6B-7C8D-4E9F-0A1B-2C3D4E5F6A7B}']
    function GetSettingsParent(AIndex: Integer): Integer;  // -1 = Root
  end;

  // === Navigation ===

  /// Host-App implementiert das — Framework benutzt es nicht direkt,
  /// aber Plugins holen es via ServiceRegistry um Frames zu wechseln
  INavigationHost = interface
    ['{5D4E5F6A-7B8C-4D9E-0F1A-2B3C4D5E6F7A}']
    procedure ShowFrame(AFrame: TFrame);
    procedure NavigateBack;
    procedure ShowSettings;
  end;

  // === Startup ===

  /// Optional: Plugin deklariert sich als Startansicht.
  /// Wenn kein Plugin IStartupView implementiert, wird das erste
  /// IFrameProvider als Fallback angezeigt.
  IStartupView = interface
    ['{7F8A9B0C-1D2E-4F3A-8B5C-6D7E8F9A0B1C}']
    function GetStartupFrame(AOwner: TComponent): TFrame;
  end;

  // === Frame Lifecycle ===

  /// Optional: Frame kann auf Sichtbarkeitswechsel reagieren (iOS-Modell).
  /// Wird vom Helper TPluginMainForm in SwitchToFrame aufgerufen.
  /// Der Frame selbst implementiert dieses Interface, nicht das Plugin.
  IFrameLifecycle = interface
    ['{9A0B1C2D-3E4F-4A5B-6C7D-8E9F0A1B2C3D}']
    procedure BeforeActivate;    // vor Visible := True
    procedure AfterActivate;     // nach Visible := True
    procedure BeforeDeactivate;  // vor Visible := False
    procedure AfterDeactivate;   // nach Visible := False
  end;

  // === Menu ===

  TMenuItemDef = record
    ID: string;         // Eindeutige ID (z.B. 'teable.sync')
    Caption: string;    // Anzeige-Text
    ParentID: string;   // '' = Top-Level, sonst ID des Eltern-Eintrags
    Order: Integer;     // Sortierung innerhalb der Ebene
    constructor Create(const AID, ACaption, AParentID: string; AOrder: Integer);
  end;

  /// Plugin liefert Menu-Definitionen; Host-App baut daraus ihr Menu
  IMenuProvider = interface
    ['{2F3A4B5C-6D7E-4F8A-9B0C-1D2E3F4A5B6C}']
    function GetMenuItems: TArray<TMenuItemDef>;
    procedure ExecuteMenuItem(const AID: string);
  end;

  // === Logging ===

  ILogger = interface
    ['{3A4B5C6D-7E8F-4A9B-0C1D-2E3F4A5B6C7D}']
    procedure Info(const AMessage: string);
    procedure Warn(const AMessage: string);
    procedure Error(const AMessage: string); overload;
    procedure Error(const AMessage: string; AException: Exception); overload;
  end;

  // === Event-Broker (Publish/Subscribe) ===

  // ACHTUNG: AData darf vom Subscriber NICHT gespeichert werden!
  // Das Objekt gehört dem Publisher und kann nach dem Callback ungültig sein
  // (insbesondere bei BPL-Entladung). Daten im Callback sofort verarbeiten.
  TEventCallback = procedure(const ATopic: string; const AData: TObject) of object;

  IEventBroker = interface
    ['{4B5C6D7E-8F9A-4B0C-1D2E-3F4A5B6C7D8E}']
    procedure Subscribe(const ATopic: string; const ACallback: TEventCallback);
    procedure Unsubscribe(const ATopic: string; const ACallback: TEventCallback);
    procedure Publish(const ATopic: string; const AData: TObject = nil);
  end;

  // === Shortcut Registry ===

  TShortcutExecuteEvent = procedure of object;
  TShortcutCanExecuteFunc = function: Boolean of object;

  TShortcutAction = record
    PluginName: string;
    ActionName: string;
    Description: string;
    DefaultShortcut: TShortCut;
    CurrentShortcut: TShortCut;
    OnExecute: TShortcutExecuteEvent;
    OnCanExecute: TShortcutCanExecuteFunc;
  end;

  /// Zentrale Shortcut-Verwaltung — Plugins registrieren Actions mit Default-Shortcuts.
  /// Host-App kann Shortcuts per UpdateShortcut ändern.
  /// TryExecute prüft CanExecute und führt die erste passende Action aus.
  IShortcutRegistry = interface
    ['{5C6D7E8F-9A0B-4C1D-2E3F-4A5B6C7D8E9F}']
    procedure RegisterAction(const APluginName, AActionName, ADescription: string;
      ADefaultShortcut: TShortCut; AOnExecute: TShortcutExecuteEvent;
      AOnCanExecute: TShortcutCanExecuteFunc);
    procedure UnregisterPlugin(const APluginName: string);
    function GetAllActions: TArray<TShortcutAction>;
    procedure UpdateShortcut(const APluginName, AActionName: string; ANewShortcut: TShortCut);
    function TryExecute(AShortcut: TShortCut): Boolean;
  end;

  // === Package-Info ===

  TPackageInfo = record
    Name: string;
    DisplayName: string;
    Version: string;
    Description: string;
    constructor Create(const AName, ADisplayName, AVersion, ADescription: string);
  end;

const
  /// Default-Icon für Plugins ohne eigenes Icon (Cube mit Ports, 24x24)
  DefaultPluginIcon =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" ' +
    'stroke="#808080" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">' +
    '<path d="M12 2l10 5v10l-10 5L2 17V7l10-5z"/>' +
    '<path d="M12 12l10-5M12 12v10M12 12L2 7"/>' +
    '<circle cx="7" cy="14.5" r="1.5"/>' +
    '<circle cx="17" cy="14.5" r="1.5"/>' +
    '<circle cx="12" cy="5.5" r="1.5"/></svg>';

implementation

{ TMenuItemDef }

constructor TMenuItemDef.Create(const AID, ACaption, AParentID: string; AOrder: Integer);
begin
  ID := AID;
  Caption := ACaption;
  ParentID := AParentID;
  Order := AOrder;
end;

{ TPackageInfo }

constructor TPackageInfo.Create(const AName, ADisplayName, AVersion, ADescription: string);
begin
  Name := AName;
  DisplayName := ADisplayName;
  Version := AVersion;
  Description := ADescription;
end;

end.
