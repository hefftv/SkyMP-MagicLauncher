# Windows installer (easy path)

## Choice: Inno Setup

Players get a single `SkyMP-MagicLauncher-Setup-<version>.exe`.

Why Inno:

- Familiar for game/mod tools  
- No admin required if installing to `{localappdata}`  
- Simple scripting; CI-friendly  
- Works cleanly with **native C++** payloads (no .NET bootstrapper)  
- Optional code signing hooks  

Alternatives (not MVP): WiX MSI, MSIX, NSIS, Squirrel.

## Layout

```text
installer/
  MagicLauncher.iss      # Inno script
  assets/
    icon.ico             # TODO
    license.txt          # TODO (project license)
build/Release/           # CMake output consumed by Inno
  magiclauncher.exe
  *.dll                  # if shared vcpkg deps
dist/                    # CI output
  SkyMP-MagicLauncher-Setup-0.1.0.exe
```

## Install locations

| Item | Path |
|------|------|
| App binaries | `{localappdata}\Programs\SkyMP-MagicLauncher\` |
| User data | `{localappdata}\SkyMP-MagicLauncher\` (LauncherHome) |
| Start menu | SkyMP MagicLauncher |
| Uninstaller | Removes app binaries; **prompt** before deleting LauncherHome/store |

Prefer **non-admin** install so players without elevation can use it.

## Inno responsibilities

1. Copy Release binaries  
2. Create Start Menu + optional Desktop shortcut  
3. Write `InstallDir` / first-run marker  
4. Do **not** bundle Skyrim, SKSE, or server modpacks  
5. Optional: associate `.skympprofile.json` → `magiclauncher.exe import`

## Build recipe (local)

```bat
cmake --preset windows-release
cmake --build --preset windows-release
ISCC installer\MagicLauncher.iss
```

## CI recipe (planned)

1. MSVC build Release  
2. `cpack` or raw copy into `installer/payload/`  
3. Run Inno Compiler  
4. Upload Setup.exe artifact  
5. Later: Authenticode sign (`SignTool=`) for SmartScreen  

## SmartScreen / AV notes

- Unsigned installs will warn — document for testers  
- Code-sign before public release  
- Recommend users allowlist LauncherHome + RuntimeRoot if AV locks hardlinks  

## What the installer must never do

- Download or redistribute Bethesda game files  
- Silently modify Steam Skyrim  
- Install unsigned SKSE into GameRoot without user action (MVP: manage RuntimeRoot only)
