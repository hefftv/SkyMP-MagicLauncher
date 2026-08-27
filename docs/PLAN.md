# SkyMP MagicLauncher — Master Plan

**One launcher · many RP servers · never reinstall Skyrim**

Last updated: 2026-08-27

## Problem

Community SkyMP RP servers ship packaged launchers/modpacks that effectively force a dedicated game tree (or stomp `Data/` / SKSE). Hopping servers means conflicting plugins, SKSE/SkyrimPlatform skew, FormID/load-order mismatches, and wasted disk.

## Goals

- One MagicLauncher install manages **N server profiles**.
- Keep Steam/GOG **GameRoot** pristine (read-only source of engine + vanilla masters).
- Fast profile switch: activate → verify runtime pins → write connection settings → launch `skse64_loader.exe`.
- Deduped **ContentStore** so shared assets are stored once.
- Import profiles from an owned-package **RE pipeline** (`ServerProfile.json`).
- Ship with an **easy Windows installer** (Inno Setup).
- Align implementation with the SkyMP stack: prefer **C++ / CMake / vcpkg**.

## Non-goals (v1–v2)

- Not a general single-player mod manager (MO2/Vortex competitor).
- Not a SkyMP server, Discord OAuth provider, or anti-cheat.
- Not a full MO2 USVFS reimplementation.
- Not redistributing proprietary server modpacks (user-imported only).
- Not Linux/Proton-first.

## Ground truth (SkyMP monorepo)

[hefftv/skymp-C](https://github.com/hefftv/skymp-C) (fork of skyrim-multiplayer/skymp) has **no desktop launcher**.

Official client path ([docs](https://github.com/hefftv/skymp-C/blob/main/docs/docs_client_installation.md)):

1. Build → `build/dist/client`
2. Copy into Skyrim SE folder
3. Require SKSE (silverlock)

Connection is driven by `Data/Platform/Plugins/skymp5-client-settings.txt` (JSON with a `.txt` extension). See [research/client-contract.md](research/client-contract.md).

## Architecture summary

```
GameRoot (Steam SE/AE, read-only)
        │
        ▼
RuntimeRoot (managed) ◄── ContentStore (CAS blobs)
        ▲                         ▲
        │                         │
   Profile overlays        packages per server
        │
 skse64_loader.exe (cwd = RuntimeRoot)
```

| Concept | Role |
|---------|------|
| **GameRoot** | Detected Skyrim SE/AE install; source of `SkyrimSE.exe` + vanilla BSAs/ESMs |
| **Profile** | Per-server identity: connection, version pins, load order, content refs |
| **ContentStore** | Content-addressed store (`sha256` → blob); shared across profiles |
| **RuntimeRoot** | Isolated tree the game actually runs from — **not** Steam’s folder |
| **LauncherHome** | `%LocalAppData%\SkyMP-MagicLauncher\` |

Full detail: [architecture/overview.md](architecture/overview.md), [architecture/isolation.md](architecture/isolation.md).

## Launch sequence

1. Acquire exclusive lock  
2. Resolve GameRoot for profile edition (SE|AE)  
3. Activate overlay into RuntimeRoot (hardlinks/junctions)  
4. Ensure SKSE / SkyrimPlatform / `skymp5-client` version pins  
5. Write `skymp5-client-settings.txt` (+ optional `plugins.txt`)  
6. Redirect saves if configured  
7. Start `skse64_loader.exe` with `cwd = RuntimeRoot`  
8. Monitor process; never leave GameRoot modified  

## Tech stack decision

**Primary: C++20 + CMake + vcpkg** for the launcher core and (initially) UI.

Rationale: skymp-C is C++/CMake/vcpkg; filesystem reparse points, process control, and hashing are natural in native code; single runtime dependency story for installers; optional later bindings.

**UI options (pick in Phase 0 spike):**

| Option | Pros | Cons |
|--------|------|------|
| **Dear ImGui + Win32/GLFW** | Pure C++, small, fits tooling vibe | Less “polished consumer” look |
| **WinUI 3 / XAML Islands** | Modern Windows UI | Heavier toolchain |
| **C# WPF shell + C++ core DLL** | Fast UI iteration (matches legacy launchers) | Dual toolchain, .NET runtime in installer |

**Recommendation:** C++ core + **Dear ImGui** for MVP; revisit WinUI if product polish needs it. See [build/tech-stack.md](build/tech-stack.md).

Community C# launchers ([RedHouse](https://github.com/Korisss/RedHouseLauncher), [UpdatesClient](https://github.com/OleksiiKulahin/skymp5-launcher)) remain **reference implementations**, not the target stack.

## Windows installer

**Inno Setup** produces one `.exe` installer players understand.

- Build: CMake → `build/Release/`  
- Package: `installer/MagicLauncher.iss` → `SkyMP-MagicLauncher-Setup-<ver>.exe`  
- Install to `{localappdata}\Programs\SkyMP-MagicLauncher` (no admin required if possible)  
- Shortcut + optional file association for `.skympprofile.json`  

See [build/windows-installer.md](build/windows-installer.md).

## RE pipeline → product

```
Owned ZIP/EXE/folder
    → tools/re-pipeline (intake → triage → extract → inventory → normalize)
    → ServerProfile.json + file-manifest.csv
    → MagicLauncher Import (CLI or UI)
    → ContentStore + Profile
    → Activate / Launch
```

Pipeline details: [reverse-engineering/pipeline.md](reverse-engineering/pipeline.md).  
Ethics: user-owned packages only; no DRM/AC bypass; do not redistribute extracted game assets.

## Phased roadmap

| Phase | Deliverable | Exit criteria |
|-------|-------------|---------------|
| **0** | Repo scaffold, docs, CMake skeleton, Inno stub, schema | Builds empty app + Setup.exe shell |
| **1** | MVP: one profile, RuntimeRoot activate, write settings, launch SKSE | Steam GameRoot unchanged; game boots for one server |
| **2** | Multi-server switch, save isolation, edition gate | Switch A↔B without reinstall |
| **3** | ContentStore + **mod store / modlists** + sequencer | Shared blobs; profile modlist UI/CLI |
| **4** | Load-order modes (server / manual / auto) + launcher diff | Server order apply + inventory diff report |
| **5** | RE pipeline stages 00–03 + import CLI | One owned ZIP → profile |
| **6** | **Discord OAuth** + PluginsNoLoad isolation | Browser login → session write |
| **7** | **Nexus** download into store | One mod file with hash + ToS gate |
| **8** | Updater adapters + in-app **bug report** form | Redacted bundle + GitHub template |
| **9** | Polish UI + signed installer | SmartScreen-friendly release |

Product feature designs: [features/](features/). Legal: [../LEGAL.md](../LEGAL.md).

## Risks

| Risk | Mitigation |
|------|------------|
| Steam updates / AE vs SE | Fingerprint GameRoot; `gameBuildHint` on profile; refuse mismatch |
| FormID / load-order skew | Profile owns `Plugins.txt`; hash parity; no LOOT auto-sort for RP packs |
| SKSE / Platform ABI skew | Version pins; fail closed |
| NTFS / privilege | Prefer junctions + hardlinks; degrade to copy |
| Dual launch | Global mutex + transactional overlay |
| AV false positives | Code-sign; document exclusions for LauncherHome/RuntimeRoot |
| Legal | Local user imports only; provenance on profiles |

## Reference sources

- [hefftv/skymp-C](https://github.com/hefftv/skymp-C)  
- [skyrim-multiplayer/skymp](https://github.com/skyrim-multiplayer/skymp) — settings, dist layout  
- [DeepWiki Getting Started](https://deepwiki.com/skyrim-multiplayer/skymp/1.1-getting-started)  
- [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher) (Frostfall) — Directory, Vortex→MO2, Client Pack, hardlink cache  
- [Alduinak skymp5-launcher](https://github.com/MesaIndigoRoleplay/alduinak/tree/main/skymp5-launcher) — MO2 isolate, settings + PluginsNoLoad  
- [FRACTAL skymp-launcher](https://github.com/FRACTAL-GAME-STUDIOS/skymp-launcher)  
- [skymp-heavy-rp](https://github.com/vinicius3232/skymp-heavy-rp)  
- [RealHartlMax/skymp-client-launcher](https://github.com/RealHartlMax/skymp-client-launcher)  
- [Korisss/RedHouseLauncher](https://github.com/Korisss/RedHouseLauncher)  

Full hyperlink index: [research/external-links.md](research/external-links.md).  
Wiki mirror (after enable): https://github.com/hefftv/SkyMP-MagicLauncher/wiki — see [build/wiki-publish.md](build/wiki-publish.md).  

## Next concrete steps

See [TODO.md](TODO.md). Highest leverage: Phase 0 scaffold → Phase 1 RuntimeRoot proof with one owned package.
