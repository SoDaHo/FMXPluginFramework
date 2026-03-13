# ShortcutDemo

Context-aware keybindings via the ShortcutRegistry.

## Architecture

```
ShortcutDemo.exe
|   DCC_UsePackage = rtl;fmx;FMXPluginFramework
|
+-- Register TEventBroker + TShortcutRegistry
+-- TBPLLoader.LoadAll(plugins.json)
|
+-- PluginEditor.bpl  -> registers Ctrl+S (Save), Ctrl+N (New)
+-- PluginSearch.bpl  -> registers Ctrl+F (Find), Ctrl+H (Replace)
|
+-- MainForm
    +-- FormKeyUp -> IShortcutRegistry.TryExecute(SC)
    +-- TMemo displays executed actions
    +-- Button "Shortcut Table" -> modal overview of all registered shortcuts
```

## What This Demo Shows

- **IShortcutRegistry**: Central shortcut management for plugin keybindings
- **Context-aware execution**: `CanExecute` callbacks determine which plugin responds
- **FormKeyUp integration**: Host forwards key presses to the registry
- **TMemoLogger**: Logger implementation that writes to a TMemo (instead of a file)
- **Shortcut table**: Modal form (TStringGrid) showing all registered shortcuts

## Files

| File | Purpose |
|------|---------|
| `ShortcutDemo.dpr` | Host app with ShortcutRegistry + EventBroker |
| `Source/uMain.pas` + `.fmx` | MainForm with shortcut handling + memo log |
| `Source/uShortcutTable.pas` + `.fmx` | Modal form with TStringGrid overview |
| `ShortcutDemo.groupproj` | Build: Framework -> 2 Plugins -> App |
| `plugins.json` | Plugin list (Editor, Search) |
| `../DemoPlugins/PluginEditor/` | Registers Ctrl+S, Ctrl+N |
| `../DemoPlugins/PluginSearch/` | Registers Ctrl+F, Ctrl+H |

## How It Works

1. Host registers `TShortcutRegistry` + `TEventBroker` as services
2. Plugins register their actions with default shortcuts in `Initialize`
3. `FormKeyUp` converts key presses to `TShortCut` and calls `TryExecute`
4. `TryExecute` checks `CanExecute` in order -- first action that is ready gets executed
5. Plugins log executed actions via `ILogger` to the memo
6. Button "Shortcut Table" opens `TfrmShortcutTable` modally with all registered shortcuts

## IShortcutRegistry Interface

### Interface Definition

```pascal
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

IShortcutRegistry = interface
  procedure RegisterAction(const APluginName, AActionName, ADescription: string;
    ADefaultShortcut: TShortCut; AOnExecute: TShortcutExecuteEvent;
    AOnCanExecute: TShortcutCanExecuteFunc);
  procedure UnregisterPlugin(const APluginName: string);
  function GetAllActions: TArray<TShortcutAction>;
  procedure UpdateShortcut(const APluginName, AActionName: string; ANewShortcut: TShortCut);
  function TryExecute(AShortcut: TShortCut): Boolean;
end;
```

### Plugin Registration

Use `scCtrl`/`scShift`/`scAlt` from `System.Classes`:

```pascal
procedure TMyPlugin.Initialize;
var Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
  begin
    (Svc as IShortcutRegistry).RegisterAction(
      'Editor', 'Save', 'Save document',
      Ord('S') or scCtrl, HandleSave, CanSave);
    (Svc as IShortcutRegistry).RegisterAction(
      'Editor', 'New', 'New document',
      Ord('N') or scCtrl, HandleNew, nil);
  end;
end;

procedure TMyPlugin.Finalize;
var Svc: IInterface;
begin
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    (Svc as IShortcutRegistry).UnregisterPlugin('Editor');
end;
```

### Host-App Integration

Forward key events to the registry in `FormKeyUp`:

```pascal
procedure TMainForm.FormKeyUp(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
var
  Svc: IInterface;
  SC: TShortCut;
begin
  SC := Key;
  if ssShift in Shift then SC := SC or scShift;
  if ssCtrl in Shift then SC := SC or scCtrl;
  if ssAlt in Shift then SC := SC or scAlt;
  if SC = 0 then Exit;
  if TServiceRegistry.Instance.GetService(IShortcutRegistry, Svc) then
    if (Svc as IShortcutRegistry).TryExecute(SC) then
      Key := 0;
end;
```

### Shortcut Conflicts

Multiple plugins can register the same shortcut (e.g. both `Ctrl+S`). `TryExecute` collects all matching actions and checks `CanExecute` in order:

- **First action whose `CanExecute` returns true** is executed, all others ignored
- **`CanExecute = nil`** means "always ready" -- the action is always executable
- **Order** = registration order (whoever calls `RegisterAction` first)

This enables context-dependent behavior: An editor plugin registers `Ctrl+S` with `CanExecute := IsEditorFocused`, a settings plugin also registers `Ctrl+S` with `CanExecute := IsSettingsVisible`. Depending on the state, the right plugin fires.

### Thread Safety

Candidates are collected under lock, `CanExecute`/`OnExecute` are called outside the lock -- same pattern as TEventBroker.
