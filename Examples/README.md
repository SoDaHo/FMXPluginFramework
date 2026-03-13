# Examples

Seven demo projects showing different architectures with the same framework.

| Demo | Architecture | Shows |
|------|-------------|-------|
| **BasicApp** | Bootstrap Helper | Plugin host in 5 lines of code. `TPluginBootstrap.Run` does everything. |
| **EventBrokerDemo** | Publish/Subscribe | 4 plugins communicate via topics. Ring pattern + broadcast + sender info via AData. |
| **ShortcutDemo** | Keybindings | Plugins register shortcuts, host executes them context-dependently. |
| **SignedPlugins** | Validation Hook | Authenticode signature verification via `OnValidateModule` before loading each plugin. |
| **HashValidation** | Manifest Hashes | SHA256 hash verification via `TManifestValidator` as `OnValidateModule` callback. |
| **CustomServiceDemo** | Custom Interfaces | Plugin-to-plugin communication via custom interfaces (IDataStore). Provider registers, consumer uses. |
| **SecureBootstrap** | Thin Bootstrapper | EXE validates BPLs before they are loaded. App logic in a separate Core BPL. Mutual validation. |

## Complexity

```
BasicApp          ->  Simple       ->  "I want to load plugins"
EventBrokerDemo   ->  Simple       ->  "I want plugins to talk to each other"
ShortcutDemo      ->  Simple       ->  "I want keybindings per plugin"
CustomServiceDemo ->  Simple       ->  "I want plugins to share services"
SignedPlugins      ->  Medium       ->  "I want to verify WHAT gets loaded (signature)"
HashValidation     ->  Medium       ->  "I want to verify WHAT gets loaded (hash)"
SecureBootstrap    ->  Advanced     ->  "I want to verify before ANYTHING gets loaded"
```

## Common Ground

- All use the same `FMXPluginFramework` without framework modifications
- All have a `.groupproj` that builds Framework + Plugins + App in correct order
- All outputs go to `Bin\$(Platform)_$(Config)\` in the repository root
- **DemoPlugins/** contains shared plugins (Alpha, Beta, Gamma, Andromeda, Editor, Search, PluginProvider, PluginConsumer, SignedPlugin, UnsignedOptional, UnsignedRequired) referenced by the demo projects
- SignedPlugins and HashValidation show two approaches for `OnValidateModule` -- combinable in a single app
- Each demo has its own README with details
