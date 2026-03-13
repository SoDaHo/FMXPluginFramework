# FMXPluginFramework

A **headless, BPL-based plugin framework** for Delphi FMX applications. Plugin lifecycle, service registration, event brokering, keybindings, and logging -- with zero UI opinions.

The internal package name is `FMXPluginFramework`.

## Why

Born from porting a monolithic VCL application to FMX for cross-platform support (Windows + Linux), and splitting it into modular, independently deployable plugins along the way. Extracted as a standalone framework so it can be reused across projects and patched independently from any host application. Made open-source to save other Delphi developers the research and boilerplate needed to build a BPL plugin system from scratch.

## Key Concepts

- **100% Headless Core** -- The framework `.dpk` contains only logic. No forms, no menus, no UI.
- **BPL Plugin System** -- Plugins are runtime packages (`.bpl`/`.dylib`/`.so`) loaded dynamically via `LoadPackage`.
- **Self-Registration** -- Plugins register in their `initialization` section. No configuration beyond `plugins.json`.
- **Shared Singleton** -- All BPLs share the same `TServiceRegistry` instance via runtime-package linking.
- **Optional Helpers** -- Ready-made MainForm, Settings UI, Splash, and Bootstrap. Not required.

## Architecture

```
Host App
  |-- links with: rtl, fmx, FMXPluginFramework (runtime packages)
  |-- loads plugins at startup via TBPLLoader
  +-- Plugin A, Plugin B, ... all share TServiceRegistry
```

## Interfaces

| Interface | Purpose | Docs |
|---|---|---|
| `IPlugin` | Lifecycle (ID, name, version, description, icon, init, finalize) | [API](API.md#iplugin), [BasicApp](Examples/BasicApp/) |
| `IFrameProvider` | Plugin provides a TFrame | [API](API.md#iframeprovider), [BasicApp](Examples/BasicApp/) |
| `IStartupView` | Plugin declares itself as startup screen (optional) | [API](API.md#istartupview) |
| `IFrameLifecycle` | Frame reacts to show/hide (optional, iOS-style) | [API](API.md#iframelifecycle) |
| `IPluginSettings` | Plugin provides settings pages | [API](API.md#ipluginsettings), [BasicApp](Examples/BasicApp/) |
| `IPluginSettingsTree` | Hierarchical settings tree | [API](API.md#ipluginsettingstree), [BasicApp](Examples/BasicApp/) |
| `IMenuProvider` | Plugin defines menus, host builds UI | [API](API.md#imenuprovider), [BasicApp](Examples/BasicApp/) |
| `INavigationHost` | Host provides frame navigation | [API](API.md#inavigationhost), [BasicApp](Examples/BasicApp/) |
| `ILogger` | File logging with rotation | [API](API.md#ilogger), [BasicApp](Examples/BasicApp/) |
| `IEventBroker` | Publish/Subscribe events | [API](API.md#ieventbroker), [EventBrokerDemo](Examples/EventBrokerDemo/) |
| `IShortcutRegistry` | Context-aware keybindings | [API](API.md#ishortcutregistry), [ShortcutDemo](Examples/ShortcutDemo/) |

Custom interfaces for plugin-to-plugin communication: [API](API.md#custom-services), [CustomServiceDemo](Examples/CustomServiceDemo/)

The loader also provides event hooks for **pre-load validation** (`OnValidateModule`), **progress reporting** (`OnProgress`), and **skip notification** (`OnModuleSkipped`). See [API reference](API.md#tbplloader).

## Quick Start

See the [BasicApp example](Examples/BasicApp/) for a complete host app in 5 lines, or the [API reference](API.md) for all details. Minimal host:

```pascal
begin
  Application.Initialize;
  TPluginBootstrap.Run(
    TBootstrapConfig.Create('MyApp', ExtractFilePath(ParamStr(0))),
    TPluginMainForm);
  TPluginBootstrap.Shutdown;
end.
```

**Critical:** The host `.dproj` must enable "Build with runtime packages" (`<DCC_UsePackage>`) and include `rtl;fmx;FMXPluginFramework`. Without runtime packages, the EXE gets its own copy of `TServiceRegistry` and plugins register in a separate instance. See [API reference](API.md#tserviceregistry) and [Delphi-Specific Notes](API.md#delphi-specific-notes).

## Examples

| Demo | Shows |
|------|-------|
| [BasicApp](Examples/BasicApp/) | Full plugin host via `TPluginBootstrap`. 5 plugin types. |
| [EventBrokerDemo](Examples/EventBrokerDemo/) | Publish/Subscribe: 4 plugins communicate via topics. |
| [ShortcutDemo](Examples/ShortcutDemo/) | Context-aware keybindings per plugin. |
| [CustomServiceDemo](Examples/CustomServiceDemo/) | Plugin-to-plugin communication via custom interfaces. |
| [SignedPlugins](Examples/SignedPlugins/) | Authenticode signature validation via `OnValidateModule`. |
| [HashValidation](Examples/HashValidation/) | SHA256 hash validation via manifest. |
| [SecureBootstrap](Examples/SecureBootstrap/) | Thin bootstrapper with mutual validation. |

## Requirements

- **Delphi 11.3+** (RAD Studio) -- developed with Delphi 13, tested with Delphi 11.3 for backwards compatibility

## Platform Support

| Platform | Status |
|---|---|
| Windows (x86/x64) | Tested, primary target |
| Linux (x64) | Tested |
| macOS (x64/ARM) | Theoretically supported by FMX + BPL, not tested |

FMX and Delphi runtime packages are cross-platform by design. The loader builds platform-specific filenames automatically (`Name.bpl` on Windows, `bplName.dylib` on macOS, `bplName.so` on Linux). The security helpers (`TSecurityValidator`) use Windows Authenticode and are no-ops on other platforms -- use the hash-based validation ([HashValidation](Examples/HashValidation/)) for cross-platform module verification.

## Security

BPL plugins are **native code** that runs directly in your process -- there is no sandbox. For production use:

- **Only load plugins from trusted sources.** An untrusted BPL has full access to your application's memory and OS APIs.
- **Validate before loading.** Use `OnValidateModule` with Authenticode signatures ([SignedPlugins](Examples/SignedPlugins/)), SHA256 hashes ([HashValidation](Examples/HashValidation/)), or both ([SecureBootstrap](Examples/SecureBootstrap/)).
- **Same Delphi version.** Framework and all plugins must be compiled with the same Delphi version and runtime packages. Mismatched BPL ABIs cause crashes.
- **The helpers are starting points.** `TSecurityValidator` and `TManifestValidator` demonstrate the patterns. For production, extend them (e.g. sign the manifest itself, pin certificate thumbprints, add version checks).

## Design Philosophy

**Interface-based, not TObject-based.** All contracts are Delphi interfaces with GUIDs -- type-safe queries, automatic lifetime management, clean separation. **Headless core** -- the host owns its UI completely. **Safe shutdown** -- `ClearAll` releases all references while BPLs are still loaded, preventing Access Violations. **Thread-safe** -- all registries use `TMonitor`, callbacks execute outside locks. See the [shutdown sequence](API.md#shutdown-sequence) for details.

## Documentation

- **[API Reference](API.md)** -- Complete interface, class, and type documentation
- **[Examples/](Examples/)** -- Each demo has its own README with practical code

## Acknowledgments

Architecture and documentation developed with AI assistance (Claude, Gemini).

## License

MIT -- see [LICENSE](LICENSE)
