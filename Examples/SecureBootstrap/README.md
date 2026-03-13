# SecureBootstrap

Thin bootstrapper architecture with mutual validation. All BPLs are verified via Authenticode **before** they are loaded.

## Architecture

```
SecureBootstrapApp.exe (Thin Bootstrapper, ~110 lines)
|   DCC_UsePackage = rtl;fmx  (NO FMXPluginFramework!)
|   Plugin.PreLoader compiled directly into EXE
|
+-- {$IFDEF RELEASE}
|   +-- TPreLoadValidator.VerifySelf (own EXE)
|   +-- TPreLoadValidator.VerifyHash + VerifyAuthenticode(FMXPluginFramework.bpl)
|   +-- TPreLoadValidator.VerifyHash + VerifyAuthenticode(SecureBootstrap.Core.bpl)
|   {$ENDIF}
|
+-- LoadPackage(FMXPluginFramework.bpl)
+-- LoadPackage(SecureBootstrap.Core.bpl)
|
+-- GetProcAddress(CoreHandle, 'RunApp')
+-- RunApp()  <- OUTSIDE Loader Lock
        |
        +-- {$IFDEF RELEASE} VerifySelf (CoreUI checks host EXE) {$ENDIF}
        +-- Application.Initialize
        +-- Show splash
        +-- Register Logger + EventBroker
        +-- TBPLLoader + OnValidateModule (checks plugin BPLs)
        +-- LoadAll -> load + initialize plugin BPLs
        +-- Application.CreateForm + Application.Run
        +-- Shutdown
```

## What This Demo Shows

- **Pre-load validation**: BPLs are checked before `LoadPackage` is called
- **Mutual validation**: EXE checks BPLs, CoreUI checks EXE
- **Thin Bootstrapper**: EXE has no framework link, only `rtl` and `fmx`
- **Loader Lock avoidance**: `RunApp` is called via `exports`/`GetProcAddress`, not in `initialization`
- **Plugin.PreLoader**: Reusable helper (`Helpers/Plugin.PreLoader.pas`) compiled directly into the EXE -- combines hash verification and Authenticode checking

## Mutual Validation

```
EXE checks outward:                  CoreUI checks inward:
+-- VerifySelf (own signature)       +-- VerifySelf (checks host EXE)
+-- Verify(Framework.bpl)           +-- OnValidateModule (plugin BPLs)
+-- Verify(CoreUI.bpl)

EXE tampered   -> CoreUI VerifySelf fails -> Halt
CoreUI tampered -> EXE Verify fails       -> Halt
Plugin tampered -> OnValidateModule fails  -> Skip/Exception
```

## Files

| File | Purpose |
|------|---------|
| `SecureBootstrapApp.dpr` | Thin Bootstrapper with `Plugin.PreLoader` |
| `Helpers/Plugin.PreLoader.pas` | Hash and Authenticode checking (compiled directly into EXE) |
| `SecureBootstrapApp.dproj` | `DCC_UsePackage = rtl;fmx` (no framework!) |
| `SecureBootstrap.Core.dpk` | Package: Startup + UI + Security |
| `SecureBootstrap.Core.dproj` | GenDll/GenPackage/RuntimeOnlyPackage |
| `Source/SecureBootstrap.Startup.pas` | TSecurityApp + `exports RunApp` |
| `Source/uMain.pas` | MainForm (displays loaded plugins) |
| `SecureBootstrap.groupproj` | Build: Framework -> Plugins -> Core -> App |
| `../DemoPlugins/` | Shared test plugins (SignedPlugin, UnsignedOptional, UnsignedRequired) |
| `plugins.json` | Plugin list with `required` flag |

## Plugin.PreLoader

`Plugin.PreLoader.pas` (from `Helpers/`) is compiled directly into the EXE, not into a package. Delphi only allows a unit in one package. If the EXE imported a unit that is also contained in a BPL, there would be a unit duplicate conflict on `LoadPackage`. The PreLoader avoids this by living as a standalone unit in the EXE. It combines:
- **VerifyAuthenticode**: WinVerifyTrust API for signature verification
- **VerifyHash**: SHA256 hash verification against a manifest (`plugins.json` with `sha256` fields)
- **VerifySelf**: Verifies the EXE itself

## Why exports Instead of initialization?

`initialization` sections run under DllMain (Loader Lock). Calling `Application.Run` there blocks COM/DirectX initialization and causes Windows deadlocks. `exports RunApp` is called via `GetProcAddress` after `LoadPackage` -- the Loader Lock is released at that point.

## Limitations

- **Windows only**: WinVerifyTrust is a Windows API. On other platforms, `VerifyAuthenticode` always returns `True`.
- **Only active in Release**: `{$IFDEF RELEASE}` -- in Debug the core checks are skipped (plugin checks via OnValidateModule still run).
- **TOCTOU**: There is a short time window between `VerifyAuthenticode` and `LoadPackage`. An attacker with write access to the file system could theoretically swap the BPL after verification.
- **No cert pinning**: Only checks whether a valid signature exists, not from whom. Any trusted certificate is accepted.
- **Manifest is unsigned**: The `plugins.json` with SHA256 hashes is not cryptographically protected itself. For production: sign the manifest or use server-side validation.
