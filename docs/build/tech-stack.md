# Tech stack: C++ vs C#

## Decision

**Prefer a native C++20 launcher** (CMake + MSVC + vcpkg), with Dear ImGui for MVP UI.

C# WPF launchers in the wild remain **references**, not the default implementation.

## Why C++ fits SkyMP

| Factor | C++ | C# (.NET 8) |
|--------|-----|-------------|
| Aligns with skymp-C / SkyrimPlatform | Same CMake/vcpkg/MSVC world | Separate toolchain |
| Installer runtime | No .NET Desktop Runtime prerequisite | Needs self-contained publish or runtime install |
| Junctions / hardlinks / processes | Direct Win32 | P/Invoke (fine, but dual mental model) |
| Binary size / AV surface | Single native EXE/DLL set | Larger self-contained bundles |
| UI speed of iteration | ImGui or WinUI heavier setup | WPF fastest for forms |
| Existing OSS launchers | Fewer modern ones | RedHouse, UpdatesClient, etc. |
| Long-term / embed in skymp tooling | Natural | Awkward |

SkyMP’s “framework stack” is already C++ (SKSE plugin, platform, serialization) plus TypeScript **inside the game**. The desktop launcher does not need Electron/Chromium — CEF already ships in-game via SkyrimPlatform.

## Recommended shape

```
magiclauncher.exe          # app + ImGui UI
magiclauncher_core.lib     # static or shared
optional: magiclauncher_cli.exe
```

Later optional: expose a C ABI from `magiclauncher_core` if a C# or scripting shell is desired — **core stays C++**.

## UI choice

1. **MVP:** Dear ImGui + Win32/GLFW — ship faster, stays pure C++  
2. **Polish:** WinUI 3 if consumer UX demands it  
3. **Hybrid (escape hatch):** C# WPF UI calling C++ core DLL — only if ImGui proves inadequate

## Libraries

- `nlohmann_json` — profiles/settings (vcpkg)  
- `spdlog` — logging  
- `imgui` — UI  
- Win32 — `CreateHardLinkW`, reparse/junctions, `CreateProcessW`  

Avoid Electron for the launcher itself.

## Build

- Generator: Visual Studio 2022 / `cmake -G "Visual Studio 17 2022" -A x64`  
- Triplet: `x64-windows`  
- RelWithDebInfo for local; Release for installer  

## What we still learn from C# launchers

- Path to `skymp5-client-settings.txt`  
- SKSE launch + Plugins.txt rewrite  
- CRC/hash verify before overlay  
- Symlink experiments in RedHouse  

Port ideas, not code, unless licenses allow and we intentionally vendor.
